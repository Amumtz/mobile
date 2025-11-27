import 'package:harmonease/models/comment.dart';

class Artikel {
  final int id;
  final String title;
  final String content;
  final List<ArtikelImage> images;
  final DateTime? createdAt;
  final List<Comment>? comments;

  Artikel({
    required this.id,
    required this.title,
    required this.content,
    required this.images,
    this.createdAt,
    this.comments,
  });

  factory Artikel.fromJson(Map<String, dynamic> json) {
    return Artikel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      images:
          (json['images'] as List<dynamic>?)
              ?.map((img) => ArtikelImage.fromJson(img))
              .toList() ??
          [],
      createdAt:
          json['created_at'] != null
              ? DateTime.parse(json['created_at'])
              : null,
      comments:
          (json['comments'] as List<dynamic>?)
              ?.map((comment) => Comment.fromJson(comment))
              .toList() ??
          [],
    );
  }

  get imageUrl => null;

  get updatedAt => null;
}

class ArtikelImage {
  final String path;
  final String? caption;

  ArtikelImage({required this.path, this.caption});

  factory ArtikelImage.fromJson(Map<String, dynamic> json) {
    return ArtikelImage(path: json['path'] ?? '', caption: json['caption']);
  }
}

class Comment {
  final int id;
  final String content;
  final User user;
  final DateTime? createdAt;

  Comment({
    required this.id,
    required this.content,
    required this.user,
    this.createdAt,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'] ?? 0,
      content: json['content'] ?? '',
      user: User.fromJson(json['user'] ?? {}),
      createdAt:
          json['created_at'] != null
              ? DateTime.parse(json['created_at'])
              : null,
    );
  }
}

class User {
  final int id;
  final String name;

  User({required this.id, required this.name});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(id: json['id'] ?? 0, name: json['name'] ?? '');
  }
}