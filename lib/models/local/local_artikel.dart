import 'package:harmonease/models/artikel.dart';

class LocalArtikel {
  int? id;
  String title;
  String content;
  String? imageUrl;
  String createdAt;
  String? updatedAt;
  int isSynced;

  LocalArtikel({
    this.id,
    required this.title,
    required this.content,
    this.imageUrl,
    required this.createdAt,
    this.updatedAt,
    this.isSynced = 1,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'image_url': imageUrl,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'is_synced': isSynced,
    };
  }

  factory LocalArtikel.fromMap(Map<String, dynamic> map) {
    return LocalArtikel(
      id: map['id'],
      title: map['title'],
      content: map['content'],
      imageUrl: map['image_url'],
      createdAt: map['created_at'],
      updatedAt: map['updated_at'],
      isSynced: map['is_synced'],
    );
  }

  // Convert from API model to local model
  factory LocalArtikel.fromArtikel(Artikel artikel) {
    return LocalArtikel(
      id: artikel.id,
      title: artikel.title,
      content: artikel.content,
      imageUrl: artikel.imageUrl,
      createdAt: artikel.createdAt?.toString() ?? '',
      updatedAt: artikel.updatedAt?.toString(),
    );
  }
}