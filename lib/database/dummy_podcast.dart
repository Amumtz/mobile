// file: lib/database/dummy_podcast.dart
import '../model/podcast.dart';

class DummyPodcastData {
  static final List<Podcast> semuaPodcast = [
    Podcast(
      id: 1,
      title: 'Mengatasi Anxiety dalam Kehidupan Sehari-hari',
      speaker: 'Dr. Sarah Wijaya',
      audioUrl: 'assets/audios/shapeofmyheart.mp3',
      imageUrl: 'assets/images/coverPodcast (1).png',
      duration: '45:30',
      category: 'Pengembangan Diri',
      description:
          'Bagaimana mengelola kecemasan dalam berbagai situasi kehidupan',
      publishDate: '2024-01-15',
      isFavorite: false,
    ),
    Podcast(
      id: 2,
      title: 'Mindfulness Meditation untuk Pemula',
      speaker: 'Budi Santoso, M.Psi',
      audioUrl: 'assets/audios/lastnight.mp3',
      imageUrl: 'assets/images/coverPodcast (2).png',
      duration: '32:15',
      category: 'Mindfulness',
      description: 'Panduan praktis meditasi mindfulness untuk pemula',
      publishDate: '2024-01-10',
      isFavorite: true,
    ),
    Podcast(
      id: 3,
      title: 'Cerita Sore: Mengatasi Stres Kerja',
      speaker: 'Dr. Anita Rahman',
      audioUrl: "assets/audios/it'syou.mp3",
      imageUrl: 'assets/images/coverPodcast (3).png',
      duration: '28:45',
      category: 'Personal Stories',
      description:
          'Berbagi pengalaman dan tips mengatasi stres di tempat kerja',
      publishDate: '2024-01-05',
      isFavorite: false,
    ),
    Podcast(
      id: 4,
      title: 'Konseling Ringan untuk Masalah Sehari-hari',
      speaker: 'Rina Hartati, M.Psi',
      audioUrl: "assets/audios/it'snotliving.mp3",
      imageUrl: 'assets/images/coverPodcast (4).png',
      duration: '52:10',
      category: 'Konseling Ringan',
      description: 'Tips praktis menghadapi masalah kehidupan sehari-hari',
      publishDate: '2024-01-01',
      isFavorite: true,
    ),
    Podcast(
      id: 5,
      title: 'Wawasan Klinis: Depresi dan Cara Mengatasinya',
      speaker: 'Dr. Andi Prasetyo',
      audioUrl: 'assets/audios/fixyou.mp3',
      imageUrl: 'assets/images/coverPodcast (5).png',
      duration: '38:20',
      category: 'Wawasan Klinis',
      description:
          'Pemahaman mendalam tentang depresi dari sudut pandang klinis',
      publishDate: '2023-12-28',
      isFavorite: false,
    ),
    Podcast(
      id: 6,
      title: 'Membangun Hubungan Interpersonal yang Sehat',
      speaker: 'Maya Sari, M.Psi',
      audioUrl: "assets/audios/fixyou.mp3",
      imageUrl: 'assets/images/coverPodcast (1).png',
      duration: '41:05',
      category: 'Interpersonal',
      description: 'Strategi membangun dan menjaga hubungan yang sehat',
      publishDate: '2023-12-25',
      isFavorite: false,
    ),
    Podcast(
      id: 7,
      title: 'Teknik Relaksasi untuk Mengatasi Insomnia',
      speaker: 'Dr. Sarah Wijaya',
      audioUrl: "assets/audios/it'snotliving.mp3",
      imageUrl: 'assets/images/coverPodcast (2).png',
      duration: '35:20',
      category: 'Mindfulness',
      description: 'Teknik praktis untuk meningkatkan kualitas tidur',
      publishDate: '2024-01-20',
      isFavorite: false,
    ),
    Podcast(
      id: 8,
      title: 'Parenting: Mendidik Anak dengan Mindful',
      speaker: 'Budi Santoso, M.Psi',
      audioUrl: 'assets/audios/lastnight.mp3',
      imageUrl: 'assets/images/coverPodcast (3).png',
      duration: '48:15',
      category: 'Pengembangan Diri',
      description: 'Strategi mindful parenting untuk orang tua',
      publishDate: '2024-01-18',
      isFavorite: false,
    ),
  ];

  // Get all podcasts
  static List<Podcast> getAllPodcasts() {
    return semuaPodcast;
  }

  // Get podcast by ID
  static Podcast? getPodcastById(int id) {
    try {
      return semuaPodcast.firstWhere((podcast) => podcast.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get podcasts by category
  static List<Podcast> getPodcastsByCategory(String category) {
    if (category == 'Semua') return semuaPodcast;
    return semuaPodcast
        .where(
          (podcast) => podcast.category.toLowerCase() == category.toLowerCase(),
        )
        .toList();
  }

  // Get favorite podcasts
  static List<Podcast> getFavoritePodcasts() {
    return semuaPodcast.where((podcast) => podcast.isFavorite).toList();
  }

  // Get all categories
  static List<String> getAllCategories() {
    final categories = semuaPodcast.map((p) => p.category).toSet();
    return ['Semua', ...categories];
  }

  // Search podcasts
  static List<Podcast> searchPodcasts(String query) {
    if (query.isEmpty) return semuaPodcast;

    final lowercaseQuery = query.toLowerCase();
    return semuaPodcast.where((podcast) {
      return podcast.title.toLowerCase().contains(lowercaseQuery) ||
          podcast.speaker.toLowerCase().contains(lowercaseQuery) ||
          podcast.description.toLowerCase().contains(lowercaseQuery);
    }).toList();
  }

  // Toggle favorite status
  static void toggleFavorite(int podcastId, bool isFavorite) {
    final index = semuaPodcast.indexWhere((p) => p.id == podcastId);
    if (index != -1) {
      semuaPodcast[index] = Podcast(
        id: semuaPodcast[index].id,
        title: semuaPodcast[index].title,
        speaker: semuaPodcast[index].speaker,
        audioUrl: semuaPodcast[index].audioUrl,
        imageUrl: semuaPodcast[index].imageUrl,
        duration: semuaPodcast[index].duration,
        category: semuaPodcast[index].category,
        description: semuaPodcast[index].description,
        publishDate: semuaPodcast[index].publishDate,
        isFavorite: isFavorite,
      );
    }
  }

  // Convert to map for database
  static List<Map<String, dynamic>> getPodcastMaps() {
    return semuaPodcast.map((podcast) => podcast.toMap()).toList();
  }
}
