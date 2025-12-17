// file: lib/database/dummy_video.dart
import '../model/video.dart';

class DummyVideoData {
  static final List<Video> semuaVideo = [
    Video(
      id: 1,
      judul: 'Meditasi Pernapasan 5 Menit untuk Pemula',
      deskripsi: 'Panduan meditasi pernapasan singkat untuk mengurangi stres dan kecemasan',
      thumbnail: 'assets/images/thumbnailvideo (2).png',
      videoPath: 'assets/videos/video.mp4',
      category: 'Meditasi',
      duration: '05:30',
      views: 12500,
      uploadDate: '2024-01-15',
    ),
    Video(
      id: 2,
      judul: 'Yoga untuk Relaksasi Pikiran',
      deskripsi: 'Serangkaian gerakan yoga yang membantu menenangkan pikiran',
      thumbnail: 'assets/images/thumbnailvideo (2).png',
      videoPath: 'assets/videos/video.mp4',
      category: 'Relaksasi',
      duration: '12:45',
      views: 8900,
      uploadDate: '2024-01-12',
    ),
    Video(
      id: 3,
      judul: 'Musik Relaksasi untuk Tidur Nyenyak',
      deskripsi: 'Musik instrumental yang menenangkan untuk membantu tidur lebih cepat',
      thumbnail: 'assets/images/thumbnailvideo (3).png',
      videoPath: 'assets/videos/video.mp4',
      category: 'Tidur',
      duration: '30:00',
      views: 25600,
      uploadDate: '2024-01-10',
    ),
    Video(
      id: 4,
      judul: 'Teknik Mengatasi Anxiety',
      deskripsi: 'Teknik praktis mengelola kecemasan sehari-hari',
      thumbnail: 'assets/images/thumbnailvideo (4).png',
      videoPath: 'assets/videos/video.mp4',
      category: 'Pengembangan Diri',
      duration: '18:20',
      views: 15400,
      uploadDate: '2024-01-08',
    ),
    Video(
      id: 5,
      judul: 'Mindful Walking di Alam',
      deskripsi: 'Panduan berjalan dengan mindfulness untuk koneksi dengan alam',
      thumbnail: 'assets/images/thumbnailvideo (5).png',
      videoPath: 'assets/videos/video.mp4',
      category: 'Mindfulness',
      duration: '15:10',
      views: 11200,
      uploadDate: '2024-01-05',
    ),
    Video(
      id: 6,
      judul: 'Membangun Kebiasaan Positif',
      deskripsi: 'Strategi membangun kebiasaan baik untuk kesehatan mental',
      thumbnail: 'assets/images/thumbnailvideo (6).png',
      videoPath: 'assets/videos/video.mp4',
      category: 'Pengembangan Diri',
      duration: '22:30',
      views: 9800,
      uploadDate: '2024-01-03',
    ),
    Video(
      id: 7,
      judul: 'Musik Klasik untuk Fokus',
      deskripsi: 'Koleksi musik klasik untuk meningkatkan konsentrasi',
      thumbnail: 'assets/images/thumbnailvideo (7).png',
      videoPath: 'assets/videos/video.mp4',
      category: 'Musik',
      duration: '45:00',
      views: 18700,
      uploadDate: '2024-01-01',
    ),
    Video(
      id: 8,
      judul: 'Meditasi Cinta Kasih (Loving Kindness)',
      deskripsi: 'Praktik meditasi untuk mengembangkan kasih sayang',
      thumbnail: 'assets/images/thumbnailvideo (8).png',
      videoPath: 'assets/videos/video.mp4',
      category: 'Meditasi',
      duration: '20:15',
      views: 13400,
      uploadDate: '2023-12-28',
    ),
  ];

  // Get all videos
  static List<Video> getAllVideos() {
    return semuaVideo;
  }

  // Get video by ID
  static Video? getVideoById(int id) {
    try {
      return semuaVideo.firstWhere((video) => video.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get videos by category
  static List<Video> getVideosByCategory(String category) {
    if (category == 'Semua') return semuaVideo;
    return semuaVideo
        .where((video) => video.category.toLowerCase() == category.toLowerCase())
        .toList();
  }

  // Get all categories
  static List<String> getAllCategories() {
    final categories = semuaVideo.map((v) => v.category).toSet();
    return ['Semua', ...categories];
  }

  // Search videos
  static List<Video> searchVideos(String query) {
    if (query.isEmpty) return semuaVideo;
    
    final lowercaseQuery = query.toLowerCase();
    return semuaVideo.where((video) {
      return video.judul.toLowerCase().contains(lowercaseQuery) ||
             video.deskripsi.toLowerCase().contains(lowercaseQuery);
    }).toList();
  }

  // Convert to map for database
  static List<Map<String, dynamic>> getVideoMaps() {
    return semuaVideo.map((video) => video.toMap()).toList();
  }
}