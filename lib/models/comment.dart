class Comment {
  final int id;
  final int artikelId;
  final int userId;
  final String content;
  final User? user;
  final DateTime? createdAt;

  Comment({
    required this.id,
    required this.artikelId,
    required this.userId,
    required this.content,
    this.user,
    this.createdAt,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'] ?? 0,
      artikelId: json['artikel_id'] ?? 0,
      userId: json['user_id'] ?? 0,
      content: json['content'] ?? '',
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'artikel_id': artikelId,
      'user_id': userId,
      'content': content,
      'user': user?.toJson(),
      'created_at': createdAt?.toIso8601String(),
    };
  }

  String get authorName => user?.name ?? 'Anonymous';
  bool isOwner(int currentUserId) => userId == currentUserId;
}

class User {
  final int id;
  final String name;

  User({
    required this.id, 
    required this.name,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}