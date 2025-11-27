import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'harmonease.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTables,
    );
  }

  Future<void> _createTables(Database db, int version) async {
    // Table untuk offline artikel
    await db.execute('''
      CREATE TABLE articles_offline (
        id INTEGER PRIMARY KEY,
        title TEXT,
        content TEXT,
        image_url TEXT,
        created_at TEXT,
        updated_at TEXT,
        is_synced INTEGER DEFAULT 1
      )
    ''');

    // Table untuk favorite articles
    await db.execute('''
      CREATE TABLE favorite_articles (
        id INTEGER PRIMARY KEY,
        title TEXT,
        content TEXT,
        image_url TEXT,
        created_at TEXT,
        saved_at TEXT
      )
    ''');

    // Table untuk konsultasi offline
    await db.execute('''
      CREATE TABLE consultations_offline (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        server_id INTEGER,
        id_psikolog INTEGER,
        nama_psikolog TEXT,
        tgl_konsul TEXT,
        jam_konsul TEXT,
        status TEXT DEFAULT 'pending',
        created_at TEXT,
        is_synced INTEGER DEFAULT 0
      )
    ''');

    // Table untuk user notes/personal journal
    await db.execute('''
      CREATE TABLE user_notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        content TEXT,
        mood TEXT,
        created_at TEXT,
        updated_at TEXT
      )
    ''');

    // Table untuk video favorit
    await db.execute('''
      CREATE TABLE favorite_videos (
        id INTEGER PRIMARY KEY,
        title TEXT,
        description TEXT,
        video_url TEXT,
        thumbnail_url TEXT,
        saved_at TEXT
      )
    ''');
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }

  // Method untuk reset database (hati-hati menggunakan ini)
  Future<void> resetDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
      String path = join(await getDatabasesPath(), 'harmonease.db');
      await deleteDatabase(path);
      _database = await _initDatabase();
    }
  }
}