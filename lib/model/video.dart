// file: lib/model/video.dart
class Video {
  final int id;
  final String judul;
  final String deskripsi;
  final String thumbnail;
  final String videoPath;
  final String category;
  final String duration;
  final int views;
  final String uploadDate;
  final bool isFavorite;

  Video({
    required this.id,
    required this.judul,
    required this.deskripsi,
    required this.thumbnail,
    required this.videoPath,
    this.category = '',
    this.duration = '',
    this.views = 0,
    this.uploadDate = '',
    this.isFavorite = false,
  });

  // Convert to Map for database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': judul,
      'description': deskripsi,
      'thumbnail_url': thumbnail,
      'video_url': videoPath,
      'category': category,
      'duration': duration,
      'views': views,
      'upload_date': uploadDate,
      'is_favorite': isFavorite ? 1 : 0,
    };
  }

  // Create from Map
  factory Video.fromMap(Map<String, dynamic> map) {
    return Video(
      id: map['id'] ?? 0,
      judul: map['title'] ?? map['judul'] ?? '',
      deskripsi: map['description'] ?? map['deskripsi'] ?? '',
      thumbnail: map['thumbnail_url'] ?? map['thumbnail'] ?? '',
      videoPath: map['video_url'] ?? map['video_path'] ?? '',
      category: map['category'] ?? '',
      duration: map['duration'] ?? '',
      views: map['views'] ?? 0,
      uploadDate: map['upload_date'] ?? '',
      isFavorite: map['is_favorite'] == 1,
    );
  }
}