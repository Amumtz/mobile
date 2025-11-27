import 'package:sqflite/sqflite.dart';

import '../local/db_service.dart';
import '../local/shared_preferences_service.dart';
import '../models/artikel.dart';
import '../models/psikolog.dart';
import '../models/konsultasi.dart';
import 'dart:convert';

class LocalStorageService {
  static final DatabaseHelper _dbHelper = DatabaseHelper();

  // ============ ARTIKEL CRUD ============
  static Future<void> saveArtikel(Artikel artikel) async {
    final db = await _dbHelper.database;
    await db.insert('articles_offline', {
      'id': artikel.id,
      'title': artikel.title,
      'content': artikel.content,
      'image_url': artikel.images.isNotEmpty ? artikel.images[0].path : '',
      'created_at': artikel.createdAt?.toIso8601String() ?? '',
      'is_synced': 1,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<List<Artikel>> getAllArtikelLocal() async {
    final db = await _dbHelper.database;
    final maps = await db.query('articles_offline');
    return List.generate(maps.length, (i) {
      return Artikel(
        id: maps[i]['id'] as int,
        title: maps[i]['title'] as String,
        content: maps[i]['content'] as String,
        images: [ArtikelImage(path: maps[i]['image_url'] as String)],
        createdAt: DateTime.parse(maps[i]['created_at'] as String),
      );
    });
  }

  static Future<Artikel?> getArtikelByIdLocal(int id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'articles_offline',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Artikel(
      id: maps[0]['id'] as int,
      title: maps[0]['title'] as String,
      content: maps[0]['content'] as String,
      images: [ArtikelImage(path: maps[0]['image_url'] as String)],
      createdAt: DateTime.parse(maps[0]['created_at'] as String),
    );
  }

  static Future<void> deleteArtikelLocal(int id) async {
    final db = await _dbHelper.database;
    await db.delete('articles_offline', where: 'id = ?', whereArgs: [id]);
  }

  // ============ FAVORITE ARTICLES CRUD ============
  static Future<void> addFavoriteArtikel(Artikel artikel) async {
    final db = await _dbHelper.database;
    await db.insert('favorite_articles', {
      'id': artikel.id,
      'title': artikel.title,
      'content': artikel.content,
      'image_url': artikel.images.isNotEmpty ? artikel.images[0].path : '',
      'created_at': artikel.createdAt?.toIso8601String() ?? '',
      'saved_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<List<Artikel>> getFavoriteArtikel() async {
    final db = await _dbHelper.database;
    final maps = await db.query('favorite_articles');
    return List.generate(maps.length, (i) {
      return Artikel(
        id: maps[i]['id'] as int,
        title: maps[i]['title'] as String,
        content: maps[i]['content'] as String,
        images: [ArtikelImage(path: maps[i]['image_url'] as String)],
        createdAt: DateTime.parse(maps[i]['created_at'] as String),
      );
    });
  }

  static Future<void> removeFavoriteArtikel(int id) async {
    final db = await _dbHelper.database;
    await db.delete('favorite_articles', where: 'id = ?', whereArgs: [id]);
  }

  // ============ KONSULTASI CRUD (OFFLINE) ============
  static Future<int> saveKonsultasiOffline(Konsultasi konsultasi) async {
    final db = await _dbHelper.database;
    return await db.insert('consultations_offline', {
      'server_id': konsultasi.id,
      'id_psikolog': konsultasi.idPsikolog,
      'nama_psikolog': konsultasi.namaPsikolog,
      'tgl_konsul': konsultasi.tglKonsul,
      'jam_konsul': konsultasi.jamKonsul,
      'status': konsultasi.status ?? 'pending',
      'created_at': DateTime.now().toIso8601String(),
      'is_synced': 0,
    });
  }

  static Future<List<Konsultasi>> getKonsultasiOffline() async {
    final db = await _dbHelper.database;
    final maps = await db.query('consultations_offline');
    return List.generate(maps.length, (i) {
      return Konsultasi(
        id: maps[i]['server_id'] as int? ?? 0,
        idPsikolog: maps[i]['id_psikolog'] as int,
        namaPsikolog: maps[i]['nama_psikolog'] as String,
        tglKonsul: maps[i]['tgl_konsul'] as String,
        jamKonsul: maps[i]['jam_konsul'] as String,
        status: maps[i]['status'] as String?,
        idClient: maps[i]['id_client'] as int? ?? 0,
      );
    });
  }

  static Future<void> deleteKonsultasiOffline(int id) async {
    final db = await _dbHelper.database;
    await db.delete('consultations_offline', where: 'id = ?', whereArgs: [id]);
  }

  // ============ USER NOTES CRUD ============
  static Future<int> saveUserNote(
    String title,
    String content,
    String mood,
  ) async {
    final db = await _dbHelper.database;
    return await db.insert('user_notes', {
      'title': title,
      'content': content,
      'mood': mood,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  static Future<List<Map<String, dynamic>>> getUserNotes() async {
    final db = await _dbHelper.database;
    return await db.query('user_notes', orderBy: 'created_at DESC');
  }

  static Future<void> updateUserNote(
    int id,
    String title,
    String content,
    String mood,
  ) async {
    final db = await _dbHelper.database;
    await db.update(
      'user_notes',
      {
        'title': title,
        'content': content,
        'mood': mood,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<void> deleteUserNote(int id) async {
    final db = await _dbHelper.database;
    await db.delete('user_notes', where: 'id = ?', whereArgs: [id]);
  }

  // ============ CACHE DATA ============
  static Future<void> cacheData(String key, dynamic data) async {
    final jsonString = jsonEncode(data);
    await SharedPreferencesService.init();
    await SharedPreferencesService.setString(key, jsonString);
  }

  static dynamic getCachedData(String key) {
    final jsonString = SharedPreferencesService.getString(key);
    if (jsonString != null) {
      return jsonDecode(jsonString);
    }
    return null;
  }
}
