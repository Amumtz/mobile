import '../local/local_artikel.dart';
import '../../local/db_service.dart';

class ArticleRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  // CREATE
  Future<int> insertArticle(LocalArtikel article) async {
    final db = await _databaseHelper.database;
    return await db.insert('articles_offline', article.toMap());
  }

  // READ ALL
  Future<List<LocalArtikel>> getOfflineArticles() async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = 
        await db.query('articles_offline', orderBy: 'created_at DESC');
    return List.generate(maps.length, (i) => LocalArtikel.fromMap(maps[i]));
  }

  // READ BY ID
  Future<LocalArtikel?> getArticleById(int id) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'articles_offline',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return LocalArtikel.fromMap(maps.first);
    }
    return null;
  }

  // UPDATE
  Future<int> updateArticle(LocalArtikel article) async {
    final db = await _databaseHelper.database;
    return await db.update(
      'articles_offline',
      article.toMap(),
      where: 'id = ?',
      whereArgs: [article.id],
    );
  }

  // DELETE
  Future<int> deleteArticle(int id) async {
    final db = await _databaseHelper.database;
    return await db.delete(
      'articles_offline',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Bulk insert untuk sync
  Future<void> bulkInsertArticles(List<LocalArtikel> articles) async {
    final db = await _databaseHelper.database;
    final batch = db.batch();
    
    for (var article in articles) {
      batch.insert('articles_offline', article.toMap());
    }
    
    await batch.commit();
  }
}