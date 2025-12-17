// file: lib/service/artikelService.dart
import '../database/databaseHelper.dart';
import '../database/dummy_artikel.dart';
import '../model/artikel.dart';

class LocalArtikelService {
  static final DatabaseHelper _dbHelper = DatabaseHelper();

  // Get all articles (from dummy/assets, not DB)
  static Future<List<Artikel>> getArticles() async {
    return Future.value(DummyArtikelData.getArticles());
  }

  // Get article by ID (from dummy/assets, not DB)
  static Future<Artikel?> getArticleById(int id) async {
    return Future.value(DummyArtikelData.getArticleById(id));
  }

  // Get articles by category (from dummy/assets, not DB)
  static Future<List<Artikel>> getArticlesByCategory(String category) async {
    if (category == 'Semua') {
      return Future.value(DummyArtikelData.getArticles());
    }
    return Future.value(DummyArtikelData.getArticlesByCategory(category));
  }

  // Add comment (saved to SQLite article_comments)
  static Future<Map<String, dynamic>> addComment({
    required int articleId,
    required int userId,
    required String content,
  }) async {
    return await _dbHelper.addComment(
      articleId: articleId,
      userId: userId,
      content: content,
    );
  }

  // Update comment
  static Future<Map<String, dynamic>> updateComment({
    required int commentId,
    required String content,
  }) async {
    return await _dbHelper.updateComment(
      commentId: commentId,
      content: content,
    );
  }

  // Delete comment
  static Future<Map<String, dynamic>> deleteComment(int commentId) async {
    return await _dbHelper.deleteComment(commentId);
  }

  // Get article comments (from DB)
  static Future<List<ArticleComment>> getArticleComments(int articleId) async {
    final commentsData = await _dbHelper.getArticleComments(articleId);
    return commentsData.map((data) => ArticleComment.fromMap(data)).toList();
  }

  // Seed default articles: NO-OP (articles come from DummyArtikelData/assets)
  static Future<void> seedDefaultArticles() async {
    return;
  }
}
