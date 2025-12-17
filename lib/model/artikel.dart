// file: models/artikel.dart
import 'package:intl/intl.dart';

class Artikel {
  final int id;
  final String title;
  final String content;
  final String category;
  final String author;
  final DateTime? createdAt;
  final List<ArticleImage> images;
  final List<ArticleComment> comments;

  Artikel({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    required this.author,
    this.createdAt,
    this.images = const [],
    this.comments = const [],
  });

  factory Artikel.fromMap(Map<String, dynamic> map) {
    return Artikel(
      id: map['id'] as int,
      title: map['title'] as String,
      content: map['content'] as String,
      category: map['category'] as String,
      author: map['author'] as String,
      createdAt:
          map['created_at'] != null
              ? DateTime.parse(map['created_at'] as String)
              : null,
      images:
          map['images'] != null && map['images'] is List
              ? List<ArticleImage>.from(
                (map['images'] as List).map(
                  (x) =>
                      x is ArticleImage
                          ? x
                          : ArticleImage.fromMap(x as Map<String, dynamic>),
                ),
              )
              : [],
      comments:
          map['comments'] != null && map['comments'] is List
              ? List<ArticleComment>.from(
                (map['comments'] as List).map(
                  (x) => ArticleComment.fromMap(x as Map<String, dynamic>),
                ),
              )
              : [],
    );
  }

  String get formattedDate {
    if (createdAt == null) return '';
    return DateFormat('dd MMMM yyyy').format(createdAt!);
  }

  String get shortContent {
    if (content.length <= 150) return content;
    return '${content.substring(0, 150)}...';
  }
}

class ArticleImage {
  final int id;
  final String path;

  ArticleImage({required this.id, required this.path});

  factory ArticleImage.fromMap(Map<String, dynamic> map) {
    return ArticleImage(id: map['id'] as int, path: map['path'] as String);
  }
}

class ArticleComment {
  final int id;
  final int articleId;
  final int userId;
  final String content;
  final DateTime createdAt;
  final Map<String, dynamic>? user;

  ArticleComment({
    required this.id,
    required this.articleId,
    required this.userId,
    required this.content,
    required this.createdAt,
    this.user,
  });

  factory ArticleComment.fromMap(Map<String, dynamic> map) {
    return ArticleComment(
      id: map['id'] as int,
      articleId: map['article_id'] as int,
      userId: map['user_id'] as int,
      content: map['content'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      user: map['user'] as Map<String, dynamic>?,
    );
  }

  String get formattedDate {
    return DateFormat('dd MMM yyyy, HH:mm').format(createdAt);
  }
}
