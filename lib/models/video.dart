// video_model.dart
class Video {
  final int id;
  final String judul;
  final String deskripsi;
  final String thumbnail;
  final String videoPath;

  Video({
    required this.id,
    required this.judul,
    required this.deskripsi,
    required this.thumbnail,
    required this.videoPath,
  });

  factory Video.fromJson(Map<String, dynamic> json) {
    return Video(
      id: json['id'],
      judul: json['judul'],
      deskripsi: json['deskripsi'],
      thumbnail: json['thumbnail'] != null 
          ? 'http://10.0.2.2:8000/storage/${json['thumbnail']}' 
          : '',
      videoPath: json['video_path'] != null 
          ? 'http://10.0.2.2:8000/storage/${json['video_path']}' 
          : '',
    );
  }
}