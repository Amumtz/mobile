// file: lib/database/databaseHelper.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'dummy_podcast.dart';
import 'dummy_video.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  static var instance;

  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'local_auth.db');
    return await openDatabase(
      path,
      version: 3, // bumped from 2 -> 3 so onUpgrade runs on devices with v2
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Preserve previous cleanup for legacy tables
    await db.execute('DROP TABLE IF EXISTS articles');
    await db.execute('DROP TABLE IF EXISTS article_images');

    // Remove duplicate/legacy Indonesian-named tables if present
    await db.execute('DROP TABLE IF EXISTS konsultasi');
    await db.execute('DROP TABLE IF EXISTS pembayaran');

    // If upgrading from versions before 3, ensure new media tables exist
    if (oldVersion < 3) {
      // Create videos table (matches _onCreate schema)
      await db.execute('''
        CREATE TABLE IF NOT EXISTS videos(
          id INTEGER PRIMARY KEY,
          title TEXT NOT NULL,
          description TEXT,
          thumbnail_url TEXT,
          video_url TEXT,
          category TEXT,
          duration TEXT,
          views INTEGER DEFAULT 0,
          upload_date TEXT,
          is_favorite INTEGER DEFAULT 0,
          created_at TEXT DEFAULT CURRENT_TIMESTAMP
        )
      ''');

      // Create video playlist tables
      await db.execute('''
        CREATE TABLE IF NOT EXISTS video_playlists(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id INTEGER,
          name TEXT NOT NULL,
          description TEXT,
          created_at TEXT DEFAULT CURRENT_TIMESTAMP,
          FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS video_playlist_items(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          playlist_id INTEGER,
          video_id INTEGER,
          added_at TEXT DEFAULT CURRENT_TIMESTAMP,
          FOREIGN KEY (playlist_id) REFERENCES video_playlists (id) ON DELETE CASCADE,
          FOREIGN KEY (video_id) REFERENCES videos (id)
        )
      ''');

      // Create indexes used by video features
      await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_videos_category ON videos(category)',
      );
      await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_videos_favorite ON videos(is_favorite)',
      );

      // Try to insert dummy data (safe-guard with try/catch so upgrade won't fail)
      try {
        await _insertPodcastDummyData(db);
      } catch (e) {
        print('Warning: failed to insert podcast dummy data on upgrade: $e');
      }
      try {
        await _insertVideoDummyData(db);
      } catch (e) {
        print('Warning: failed to insert video dummy data on upgrade: $e');
      }
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT UNIQUE,
        name TEXT NOT NULL,
        password TEXT NOT NULL,
        phone TEXT,
        dob TEXT,
        gender TEXT,
        avatar_url TEXT,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT,
        last_login TEXT,
        is_active INTEGER DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS sessions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        token TEXT,
        device_info TEXT,
        login_at TEXT DEFAULT CURRENT_TIMESTAMP,
        logout_at TEXT,
        is_valid INTEGER DEFAULT 1,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS health_tests(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        test_type TEXT NOT NULL,
        test_date TEXT NOT NULL,
        result TEXT,
        score TEXT,
        color TEXT,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS consultations(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        psychologist_name TEXT,
        consultation_date TEXT,
        consultation_time TEXT,
        status TEXT,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS payments(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        service TEXT,
        payment_date TEXT,
        amount TEXT,
        status TEXT,
        payment_method TEXT,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS article_comments(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        article_id INTEGER,
        user_id INTEGER,
        content TEXT NOT NULL,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE SET NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS konsultasi(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        psikolog_id INTEGER NOT NULL,
        nama_psikolog TEXT NOT NULL,
        spesialisasi TEXT NOT NULL,
        tanggal TEXT NOT NULL,
        waktu TEXT NOT NULL,
        durasi INTEGER NOT NULL,
        total_harga INTEGER NOT NULL,
        metode TEXT NOT NULL,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS pembayaran(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        konsultasi_id INTEGER NOT NULL,
        metode_pembayaran TEXT NOT NULL,
        bank TEXT,
        total_bayar INTEGER NOT NULL,
        status TEXT NOT NULL,
        tanggal_pembayaran TEXT NOT NULL
      )
    ''');

    await db.execute(''' 
      CREATE TABLE IF NOT EXISTS podcasts(
        id INTEGER PRIMARY KEY,
        title TEXT NOT NULL,
        speaker TEXT NOT NULL,
        audio_url TEXT,
        image_url TEXT,
        duration TEXT,
        category TEXT,
        description TEXT,
        publish_date TEXT,
        is_favorite INTEGER DEFAULT 0,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS playlists(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        name TEXT NOT NULL,
        description TEXT,
        cover_image TEXT,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS playlist_podcasts(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        playlist_id INTEGER,
        podcast_id INTEGER,
        position INTEGER,
        added_at TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (playlist_id) REFERENCES playlists (id) ON DELETE CASCADE,
        FOREIGN KEY (podcast_id) REFERENCES podcasts (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS videos(
        id INTEGER PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT,
        thumbnail_url TEXT,
        video_url TEXT,
        category TEXT,
        duration TEXT,
        views INTEGER DEFAULT 0,
        upload_date TEXT,
        is_favorite INTEGER DEFAULT 0,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS video_playlists(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        name TEXT NOT NULL,
        description TEXT,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS video_playlist_items(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        playlist_id INTEGER,
        video_id INTEGER,
        added_at TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (playlist_id) REFERENCES video_playlists (id) ON DELETE CASCADE,
        FOREIGN KEY (video_id) REFERENCES videos (id)
      )
    ''');

    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_users_email ON users(email)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_sessions_token ON sessions(token)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_sessions_user_id ON sessions(user_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_tests_user_id ON health_tests(user_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_consults_user_id ON consultations(user_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_payments_user_id ON payments(user_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_comments_article ON article_comments(article_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_comments_user ON article_comments(user_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_podcasts_category ON podcasts(category)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_podcasts_favorite ON podcasts(is_favorite)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_playlists_user ON playlists(user_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_playlist_podcasts_playlist ON playlist_podcasts(playlist_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_playlist_podcasts_podcast ON playlist_podcasts(podcast_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_videos_category ON videos(category)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_videos_favorite ON videos(is_favorite)',
    );
  }

  // ==================== USER ====================
  String _hash(String input) => sha256.convert(utf8.encode(input)).toString();

  Future<Map<String, dynamic>> registerUser({
    required String email,
    required String name,
    required String password,
    String? phone,
    String? dob,
    String? gender,
  }) async {
    final db = await database;
    try {
      final exists = await getUserByEmail(email);
      if (exists != null) {
        return {'success': false, 'message': 'Email sudah terdaftar'};
      }
      final hashed = _hash(password);
      final id = await db.insert('users', {
        'email': email,
        'name': name,
        'password': hashed,
        'phone': phone,
        'dob': dob,
        'gender': gender,
        'created_at': DateTime.now().toIso8601String(),
      });
      await _addDefaultData(db, id);
      return {'success': true, 'message': 'Registrasi berhasil', 'user_id': id};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>?> loginUser({
    required String email,
    required String password,
    String? deviceInfo,
  }) async {
    final db = await database;
    try {
      final hashed = _hash(password);
      final users = await db.query(
        'users',
        where: 'email = ? AND password = ? AND is_active = 1',
        whereArgs: [email, hashed],
      );
      if (users.isEmpty) {
        return {'success': false, 'message': 'Email atau password salah'};
      }
      final user = Map<String, dynamic>.from(users.first);
      final token = _generateToken();
      await db.insert('sessions', {
        'user_id': user['id'],
        'token': token,
        'device_info': deviceInfo ?? 'Unknown Device',
        'login_at': DateTime.now().toIso8601String(),
      });
      await db.update(
        'users',
        {'last_login': DateTime.now().toIso8601String()},
        where: 'id = ?',
        whereArgs: [user['id']],
      );
      user.remove('password');
      return {'success': true, 'access_token': token, 'user': user};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    if (result.isNotEmpty) {
      final user = Map<String, dynamic>.from(result.first);
      user.remove('password');
      return user;
    }
    return null;
  }

  Future<Map<String, dynamic>?> getUserById(int id) async {
    final db = await database;
    final result = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (result.isNotEmpty) {
      final user = Map<String, dynamic>.from(result.first);
      user.remove('password');
      return user;
    }
    return null;
  }

  // ==================== SESSION ====================
  String _generateToken() {
    final base = DateTime.now().millisecondsSinceEpoch.toString();
    final random = _hash(base + DateTime.now().toString());
    return 'token_$random';
  }

  Future<Map<String, dynamic>?> validateSession(String token) async {
    final db = await database;
    final sessions = await db.query(
      'sessions',
      where: 'token = ? AND is_valid = 1 AND logout_at IS NULL',
      whereArgs: [token],
    );
    if (sessions.isEmpty) return null;
    final session = sessions.first;
    final user = await getUserById(session['user_id'] as int);
    return {'session': session, 'user': user};
  }

  Future<void> logout(String token) async {
    final db = await database;
    await db.update(
      'sessions',
      {'is_valid': 0, 'logout_at': DateTime.now().toIso8601String()},
      where: 'token = ?',
      whereArgs: [token],
    );
  }

  Future<void> _addDefaultData(Database db, int userId) async {
    // Add default health tests
    await db.insert('health_tests', {
      'user_id': userId,
      'test_type': 'Tes Depresi',
      'test_date': DateTime(2023, 10, 15).toIso8601String(),
      'result': 'Sedang',
      'score': '65/100',
      'color': 'orange',
    });
    await db.insert('health_tests', {
      'user_id': userId,
      'test_type': 'Tes Kecemasan',
      'test_date': DateTime(2023, 9, 28).toIso8601String(),
      'result': 'Rendah',
      'score': '30/100',
      'color': 'green',
    });
    await db.insert('consultations', {
      'user_id': userId,
      'psychologist_name': 'Dr. Sarah',
      'consultation_date': DateTime(2023, 11, 5).toIso8601String(),
      'consultation_time': '14:00',
      'status': 'Selesai',
    });
    await db.insert('payments', {
      'user_id': userId,
      'service': 'Konsultasi dengan Dr. Sarah',
      'payment_date': DateTime(2023, 11, 5).toIso8601String(),
      'amount': 'Rp 250.000',
      'status': 'Lunas',
      'payment_method': 'OVO',
    });

    // Insert dummy podcast data if needed
    await _insertPodcastDummyData(db);
    await _insertVideoDummyData(db);
  }

  // ==================== RIWAYAT ====================
  Future<List<Map<String, dynamic>>> getHealthTests(int userId) async {
    final db = await database;
    return await db.query(
      'health_tests',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'test_date DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getConsultations(int userId) async {
    final db = await database;
    return await db.query(
      'consultations',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'consultation_date DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getPayments(int userId) async {
    final db = await database;
    return await db.query(
      'payments',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'payment_date DESC',
    );
  }

  // ==================== KOMENTAR ARTIKEL ====================
  Future<List<Map<String, dynamic>>> getArticleComments(int articleId) async {
    final db = await database;
    return await db.query(
      'article_comments',
      where: 'article_id = ?',
      whereArgs: [articleId],
      orderBy: 'created_at DESC',
    );
  }

  Future<Map<String, dynamic>> addComment({
    required int articleId,
    required int userId,
    required String content,
  }) async {
    final db = await database;
    try {
      final id = await db.insert('article_comments', {
        'article_id': articleId,
        'user_id': userId,
        'content': content,
        'created_at': DateTime.now().toIso8601String(),
      });
      final user = await getUserById(userId);
      return {
        'success': true,
        'message': 'Komentar berhasil ditambahkan',
        'comment': {
          'id': id,
          'article_id': articleId,
          'user_id': userId,
          'content': content,
          'created_at': DateTime.now().toIso8601String(),
          'user': user,
        },
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Gagal menambahkan komentar: ${e.toString()}',
      };
    }
  }

  Future<Map<String, dynamic>> updateComment({
    required int commentId,
    required String content,
  }) async {
    final db = await database;
    try {
      final rows = await db.update(
        'article_comments',
        {'content': content, 'updated_at': DateTime.now().toIso8601String()},
        where: 'id = ?',
        whereArgs: [commentId],
      );
      return {
        'success': rows > 0,
        'message':
            rows > 0
                ? 'Komentar berhasil diupdate'
                : 'Komentar tidak ditemukan',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Gagal mengupdate komentar: ${e.toString()}',
      };
    }
  }

  Future<Map<String, dynamic>> deleteComment(int commentId) async {
    final db = await database;
    try {
      final rows = await db.delete(
        'article_comments',
        where: 'id = ?',
        whereArgs: [commentId],
      );
      return {
        'success': rows > 0,
        'message':
            rows > 0 ? 'Komentar berhasil dihapus' : 'Komentar tidak ditemukan',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Gagal menghapus komentar: ${e.toString()}',
      };
    }
  }

  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    final db = await database;
    try {
      final users = await db.query(
        'users',
        where: 'email = ?',
        whereArgs: [email],
      );

      if (users.isEmpty) {
        return {'success': false, 'message': 'Email tidak terdaftar'};
      }

      final hashed = _hash(newPassword);
      final rows = await db.update(
        'users',
        {'password': hashed, 'updated_at': DateTime.now().toIso8601String()},
        where: 'email = ?',
        whereArgs: [email],
      );

      return {
        'success': rows > 0,
        'message':
            rows > 0 ? 'Password berhasil direset' : 'Gagal mereset password',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Gagal mereset password: ${e.toString()}',
      };
    }
  }

  Future<Map<String, dynamic>> updateProfile({
    required int userId,
    String? name,
    String? phone,
    String? dob,
    String? gender,
    String? avatarUrl,
  }) async {
    final db = await database;
    try {
      final updates = <String, dynamic>{};
      if (name != null) updates['name'] = name;
      if (phone != null) updates['phone'] = phone;
      if (dob != null) updates['dob'] = dob;
      if (gender != null) updates['gender'] = gender;
      if (avatarUrl != null) updates['avatar_url'] = avatarUrl;
      if (updates.isEmpty) {
        return {
          'success': false,
          'message': 'Tidak ada perubahan untuk disimpan',
        };
      }
      updates['updated_at'] = DateTime.now().toIso8601String();

      final rows = await db.update(
        'users',
        updates,
        where: 'id = ?',
        whereArgs: [userId],
      );

      if (rows > 0) {
        final updatedUser = await getUserById(userId);
        return {
          'success': true,
          'message': 'Profil berhasil diperbarui',
          'user': updatedUser,
        };
      } else {
        return {'success': false, 'message': 'User tidak ditemukan'};
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Gagal memperbarui profil: ${e.toString()}',
      };
    }
  }

  Future<Map<String, dynamic>> changePassword({
    required String email,
    required String oldPassword,
    required String newPassword,
  }) async {
    final db = await database;
    try {
      final rows = await db.query(
        'users',
        columns: ['id', 'password'],
        where: 'email = ?',
        whereArgs: [email],
      );

      if (rows.isEmpty) {
        return {'success': false, 'message': 'Email tidak terdaftar'};
      }

      final row = rows.first;
      final storedHash = row['password'] as String? ?? '';
      final hashedOld = _hash(oldPassword);

      if (storedHash != hashedOld) {
        return {'success': false, 'message': 'Password lama salah'};
      }

      final hashedNew = _hash(newPassword);
      final updated = await db.update(
        'users',
        {'password': hashedNew, 'updated_at': DateTime.now().toIso8601String()},
        where: 'email = ?',
        whereArgs: [email],
      );

      return {
        'success': updated > 0,
        'message':
            updated > 0
                ? 'Password berhasil diubah'
                : 'Gagal mengubah password',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Gagal mengganti password: ${e.toString()}',
      };
    }
  }

  // ==================== KONSULTASI / PEMBAYARAN (wrappers) ====================
  Future<int> insertKonsultasi(Map<String, dynamic> row) async {
    final db = await database;
    // Map provided fields to the canonical 'consultations' table columns
    final mapped = <String, dynamic>{
      'user_id': row['user_id'],
      // canonical column name in DB: 'psychologist_name'
      'psychologist_name': row['nama_psikolog'] ?? row['psychologist_name'],
      // canonical consultation date/time columns
      'consultation_date': row['tanggal'] ?? row['consultation_date'],
      'consultation_time': row['waktu'] ?? row['consultation_time'],
      // status defaults to 'Menunggu Pembayaran' if not provided
      'status': row['status'] ?? 'Menunggu Pembayaran',
    };

    // Remove any null entries so SQLite doesn't try to insert explicit NULL columns that don't exist
    mapped.removeWhere((key, value) => value == null);
    return await db.insert('consultations', mapped);
  }

  Future<int> insertPembayaran(Map<String, dynamic> row) async {
    final db = await database;
    // Map to canonical 'payments' table columns:
    // payments schema (created): id, user_id, service, payment_date, amount, status, payment_method
    final mapped = <String, dynamic>{
      'user_id': row['user_id'],
      // prefer explicit 'service' if provided, else derive from context
      'service':
          row['service'] ??
          row['service_description'] ??
          row['service_name'] ??
          (row['konsultasi_desc'] != null ? row['konsultasi_desc'] : null),
      'payment_date':
          row['payment_date']?.toString() ??
          row['tanggal_pembayaran']?.toString() ??
          DateTime.now().toIso8601String(),
      // amount: prefer 'amount', fallback to 'total_bayar' then 'total_harga'
      'amount':
          row['amount']?.toString() ??
          row['total_bayar']?.toString() ??
          row['total_harga']?.toString() ??
          '0',
      'status': row['status'] ?? 'Lunas',
      'payment_method':
          row['metode_pembayaran'] ??
          row['payment_method'] ??
          row['metode'] ??
          '',
    };

    mapped.removeWhere((key, value) => value == null);
    return await db.insert('payments', mapped);
  }

  Future<List<Map<String, dynamic>>> getKonsultasiByUserId(int userId) async {
    final db = await database;
    return await db.query(
      'consultations',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'consultation_date DESC',
    );
  }

  // Get all podcasts
  Future<List<Map<String, dynamic>>> getAllPodcasts() async {
    final db = await database;
    final podcasts = await db.query('podcasts', orderBy: 'publish_date DESC');

    // Jika tabel kosong, insert dummy data terlebih dahulu
    if (podcasts.isEmpty) {
      await _insertPodcastDummyData(db);
      return await db.query('podcasts', orderBy: 'publish_date DESC');
    }

    return podcasts;
  }

  // Get podcasts by category
  Future<List<Map<String, dynamic>>> getPodcastsByCategory(
    String category,
  ) async {
    final db = await database;
    return await db.query(
      'podcasts',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'publish_date DESC',
    );
  }

  // Get favorite podcasts
  Future<List<Map<String, dynamic>>> getFavoritePodcasts() async {
    final db = await database;
    return await db.query(
      'podcasts',
      where: 'is_favorite = 1',
      orderBy: 'title',
    );
  }

  // Toggle favorite status
  Future<int> togglePodcastFavorite(int podcastId, bool isFavorite) async {
    final db = await database;
    return await db.update(
      'podcasts',
      {'is_favorite': isFavorite ? 1 : 0},
      where: 'id = ?',
      whereArgs: [podcastId],
    );
  }

  // Search podcasts
  Future<List<Map<String, dynamic>>> searchPodcasts(String query) async {
    final db = await database;
    return await db.rawQuery(
      '''
      SELECT * FROM podcasts 
      WHERE title LIKE ? OR speaker LIKE ? OR description LIKE ?
      ORDER BY publish_date DESC
    ''',
      ['%$query%', '%$query%', '%$query%'],
    );
  }

  // Get podcast by ID
  Future<Map<String, dynamic>?> getPodcastById(int id) async {
    final db = await database;
    final result = await db.query('podcasts', where: 'id = ?', whereArgs: [id]);
    return result.isNotEmpty ? result.first : null;
  }

  // ==================== PLAYLIST METHODS ====================

  // Create playlist
  Future<int> createPlaylist({
    required int userId,
    required String name,
    String? description,
    String? coverImage,
  }) async {
    final db = await database;
    return await db.insert('playlists', {
      'user_id': userId,
      'name': name,
      'description': description,
      'cover_image': coverImage,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  // Get user's playlists
  Future<List<Map<String, dynamic>>> getUserPlaylists(int userId) async {
    final db = await database;
    return await db.query(
      'playlists',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
  }

  // Get playlist by ID
  Future<Map<String, dynamic>?> getPlaylistById(int playlistId) async {
    final db = await database;
    final result = await db.query(
      'playlists',
      where: 'id = ?',
      whereArgs: [playlistId],
    );
    return result.isNotEmpty ? result.first : null;
  }

  // Update playlist
  Future<int> updatePlaylist({
    required int playlistId,
    String? name,
    String? description,
    String? coverImage,
  }) async {
    final db = await database;
    final updates = <String, dynamic>{
      'updated_at': DateTime.now().toIso8601String(),
    };
    if (name != null) updates['name'] = name;
    if (description != null) updates['description'] = description;
    if (coverImage != null) updates['cover_image'] = coverImage;

    return await db.update(
      'playlists',
      updates,
      where: 'id = ?',
      whereArgs: [playlistId],
    );
  }

  // Delete playlist
  Future<int> deletePlaylist(int playlistId) async {
    final db = await database;
    return await db.delete(
      'playlists',
      where: 'id = ?',
      whereArgs: [playlistId],
    );
  }

  // Add podcast to playlist
  Future<int> addToPlaylist({
    required int playlistId,
    required int podcastId,
  }) async {
    final db = await database;

    // Check if already exists
    final existing = await db.query(
      'playlist_podcasts',
      where: 'playlist_id = ? AND podcast_id = ?',
      whereArgs: [playlistId, podcastId],
    );

    if (existing.isNotEmpty) {
      return 0; // Already exists
    }

    // Get current position
    final count = await db.rawQuery(
      'SELECT COUNT(*) as count FROM playlist_podcasts WHERE playlist_id = ?',
      [playlistId],
    );
    final position = count.first['count'] as int;

    return await db.insert('playlist_podcasts', {
      'playlist_id': playlistId,
      'podcast_id': podcastId,
      'position': position,
      'added_at': DateTime.now().toIso8601String(),
    });
  }

  // Remove podcast from playlist
  Future<int> removeFromPlaylist({
    required int playlistId,
    required int podcastId,
  }) async {
    final db = await database;
    return await db.delete(
      'playlist_podcasts',
      where: 'playlist_id = ? AND podcast_id = ?',
      whereArgs: [playlistId, podcastId],
    );
  }

  // Get podcasts in playlist
  Future<List<Map<String, dynamic>>> getPlaylistPodcasts(int playlistId) async {
    final db = await database;
    return await db.rawQuery(
      '''
      SELECT p.*, pp.added_at 
      FROM podcasts p
      INNER JOIN playlist_podcasts pp ON p.id = pp.podcast_id
      WHERE pp.playlist_id = ?
      ORDER BY pp.position ASC
    ''',
      [playlistId],
    );
  }

  // Check if podcast is in playlist
  Future<bool> isPodcastInPlaylist(int playlistId, int podcastId) async {
    final db = await database;
    final result = await db.query(
      'playlist_podcasts',
      where: 'playlist_id = ? AND podcast_id = ?',
      whereArgs: [playlistId, podcastId],
    );
    return result.isNotEmpty;
  }

  // Reorder playlist items
  Future<void> reorderPlaylistItems({
    required int playlistId,
    required List<int> podcastIds,
  }) async {
    final db = await database;

    await db.transaction((txn) async {
      for (var i = 0; i < podcastIds.length; i++) {
        await txn.update(
          'playlist_podcasts',
          {'position': i},
          where: 'playlist_id = ? AND podcast_id = ?',
          whereArgs: [playlistId, podcastIds[i]],
        );
      }
    });
  }

  // Get user's default playlist (creates if doesn't exist)
  Future<int> getUserDefaultPlaylist(int userId) async {
    final db = await database;

    // Check if default playlist exists
    final existing = await db.query(
      'playlists',
      where: 'user_id = ? AND name = ?',
      whereArgs: [userId, 'Favorit Saya'],
    );

    if (existing.isNotEmpty) {
      return existing.first['id'] as int;
    }

    // Create default playlist
    return await createPlaylist(
      userId: userId,
      name: 'Favorit Saya',
      description: 'Playlist default untuk podcast favorit Anda',
    );
  }

  Future<void> _insertPodcastDummyData(Database db) async {
    try {
      // DummyPodcastData.getPodcastMaps() harus mengembalikan List<Map<String, dynamic>>
      final podcastMaps = DummyPodcastData.getPodcastMaps();
      for (var podcast in podcastMaps) {
        await db.insert(
          'podcasts',
          podcast,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    } catch (e) {
      // jangan crash saat inisialisasi DB — log saja
      print('Gagal memasukkan dummy podcast: $e');
    }
  }

  // databaseHelper.dart (tambahkan method video)
  Future<void> _insertVideoDummyData(Database db) async {
    try {
      final videoMaps = DummyVideoData.getVideoMaps();
      for (var video in videoMaps) {
        await db.insert(
          'videos',
          video,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    } catch (e) {
      print('Gagal memasukkan dummy video: $e');
    }
  }

  // ==================== VIDEO METHODS ====================

  Future<List<Map<String, dynamic>>> getAllVideos() async {
    final db = await database;
    final videos = await db.query('videos', orderBy: 'upload_date DESC');

    if (videos.isEmpty) {
      await _insertVideoDummyData(db);
      return await db.query('videos', orderBy: 'upload_date DESC');
    }

    return videos;
  }

  Future<List<Map<String, dynamic>>> getVideosByCategory(
    String category,
  ) async {
    final db = await database;
    if (category == 'Semua') {
      return await db.query('videos', orderBy: 'upload_date DESC');
    }

    return await db.query(
      'videos',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'upload_date DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getFavoriteVideos() async {
    final db = await database;
    return await db.query('videos', where: 'is_favorite = 1', orderBy: 'title');
  }

  Future<int> toggleVideoFavorite(int videoId, bool isFavorite) async {
    final db = await database;
    return await db.update(
      'videos',
      {'is_favorite': isFavorite ? 1 : 0},
      where: 'id = ?',
      whereArgs: [videoId],
    );
  }

  Future<Map<String, dynamic>?> getVideoById(int id) async {
    final db = await database;
    final result = await db.query('videos', where: 'id = ?', whereArgs: [id]);
    return result.isNotEmpty ? result.first : null;
  }

  Future<int> incrementVideoViews(int videoId) async {
    final db = await database;

    // Get current views
    final video = await getVideoById(videoId);
    if (video == null) return 0;

    final currentViews = video['views'] as int? ?? 0;

    // Update views
    return await db.update(
      'videos',
      {'views': currentViews + 1},
      where: 'id = ?',
      whereArgs: [videoId],
    );
  }

  Future<List<Map<String, dynamic>>> searchVideos(String query) async {
    final db = await database;
    return await db.rawQuery(
      '''
      SELECT * FROM videos 
      WHERE title LIKE ? OR description LIKE ?
      ORDER BY upload_date DESC
      ''',
      ['%$query%', '%$query%'],
    );
  }

  // ==================== VIDEO PLAYLIST METHODS ====================

  Future<int> createVideoPlaylist({
    required int userId,
    required String name,
    String? description,
  }) async {
    final db = await database;
    return await db.insert('video_playlists', {
      'user_id': userId,
      'name': name,
      'description': description,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> getUserVideoPlaylists(int userId) async {
    final db = await database;
    return await db.query(
      'video_playlists',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
  }

  Future<int> addVideoToPlaylist({
    required int playlistId,
    required int videoId,
  }) async {
    final db = await database;

    // Check if already exists
    final existing = await db.query(
      'video_playlist_items',
      where: 'playlist_id = ? AND video_id = ?',
      whereArgs: [playlistId, videoId],
    );

    if (existing.isNotEmpty) {
      return 0; // Already exists
    }

    return await db.insert('video_playlist_items', {
      'playlist_id': playlistId,
      'video_id': videoId,
      'added_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> getVideoPlaylistVideos(
    int playlistId,
  ) async {
    final db = await database;
    return await db.rawQuery(
      '''
      SELECT v.*, vpi.added_at 
      FROM videos v
      INNER JOIN video_playlist_items vpi ON v.id = vpi.video_id
      WHERE vpi.playlist_id = ?
      ORDER BY vpi.added_at DESC
      ''',
      [playlistId],
    );
  }
}
