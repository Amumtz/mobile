import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:harmonease/screen/profile/profile_screen.dart';
import 'package:harmonease/screen/beranda/beranda_screen.dart';
import 'package:harmonease/services/api_service.dart';
import 'videoView.dart';
import '../podcast/podcastKategori.dart';
import '../konsultasi/daftarpsikolog.dart';
import '../../models/video.dart';


class VideoKategoriPage extends StatefulWidget {
  const VideoKategoriPage({super.key});

  @override
  State<VideoKategoriPage> createState() => _VideoKategoriPageState();
}

class _VideoKategoriPageState extends State<VideoKategoriPage> {
  late Future<List<Video>> _videosFuture;

  @override
  void initState() {
    super.initState();
    _videosFuture = ApiService.fetchVideos();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Video',
          style: GoogleFonts.kanit(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.cast)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_outlined)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.search)),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Categories Chips
            SizedBox(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  const SizedBox(width: 12),
                  _buildCategoryChip('Semua', isActive: true),
                  _buildCategoryChip('Musik'),
                  _buildCategoryChip('Podcast'),
                  _buildCategoryChip('Meditasi'),
                  _buildCategoryChip('Relaksasi'),
                  _buildCategoryChip('Tidur'),
                  const SizedBox(width: 12),
                ],
              ),
            ),
            
            // Featured Content
            _buildContentSection(
              context,
              title: 'Rekomendasi untuk Anda',
              contents: _featuredContents,
            ),
            
            // Popular Content
            _buildContentSection(
              context,
              title: 'Populer Hari Ini',
              contents: _popularContents,
            ),
            
            // Relaxation Content
            _buildContentSection(
              context,
              title: 'Relaksasi & Meditasi',
              contents: _relaxationContents,
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(context),
    );
  }

  Widget _buildCategoryChip(String label, {bool isActive = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Chip(
        label: Text(label),
        backgroundColor: isActive ? const Color(0xFF7AD8FE) : Colors.grey[200],
        labelStyle: TextStyle(
          color: isActive ? Colors.white : Colors.black,
        ),
      ),
    );
  }

  Widget _buildContentSection(BuildContext context, {
    required String title, 
    required List<Map<String, dynamic>> contents
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: contents.length,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () {
                  // Navigator.push(
                  //   context,
                  //   MaterialPageRoute(
                  //     builder: (context) => VideoPlayerScreen(content: contents[index]),
                  //   ),
                  // );
                },
                child: _buildContentCard(contents[index]),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildContentCard(Map<String, dynamic> content) {
    return Container(
      width: 160,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              content['image']!,
              height: 120,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content['title']!,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            content['author']!,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

   Widget _buildBottomNavigationBar(BuildContext context) {
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildBottomNavItem(
            iconUrl:
                'https://storage.googleapis.com/codeless-app.appspot.com/uploads%2Fimages%2F0Rvjcy1OR9Q_Wgp2LFGg%2Fd1a72f7d-cf4b-4309-b718-0274934e3f8a.png',
            isActive: false,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => Beranda()),
              );
            },
          ),
          _buildBottomNavItem(
            iconUrl:
                'https://storage.googleapis.com/codeless-app.appspot.com/uploads%2Fimages%2F0Rvjcy1OR9Q_Wgp2LFGg%2Ff876840a-c4a4-41ae-b2c9-68f6c124ec37.png',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => DiscoverPage()),
              );
            },
          ),
          _buildBottomNavItem(
            iconUrl:
                'https://storage.googleapis.com/codeless-app.appspot.com/uploads%2Fimages%2F0Rvjcy1OR9Q_Wgp2LFGg%2Fcdc176ab-0d0a-4c01-8da3-c0bb4ad5feed.png',
            isActive: false,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => DaftarPsikolog()),
              );
            },
          ),
          _buildBottomNavItem(
            iconUrl:
                'https://storage.googleapis.com/codeless-app.appspot.com/uploads%2Fimages%2F0Rvjcy1OR9Q_Wgp2LFGg%2Fd2702d87-6748-4e72-bd4e-4f5147b8cedf.png',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ProfileScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  // Helper widget for bottom navigation items
  Widget _buildBottomNavItem({
    required String iconUrl,
    bool isActive = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color:
              isActive
                  ? const Color(0xFF7AD8FE).withOpacity(0.2)
                  : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Image.network(
          iconUrl,
          width: 24,
          height: 24,
          color:
              isActive
                  ? const Color(0xFF7AD8FE)
                  : Colors.black.withOpacity(0.6),
        ),
      ),
    );
  }

  // Sample data
  static final List<Map<String, String>> _featuredContents = [
    {
      'image': 'https://i.ytimg.com/vi/5qap5aO4i9A/maxresdefault.jpg',
      'title': 'Lofi Hip Hop Radio - Chill Beats',
      'author': 'ChilledCow',
      'videoUrl': 'assets\video\videoplayback.mp4',
      'description': 'Relaxing lofi hip hop music for studying, working, and relaxing.',
      'views': '1.2M views',
      'uploadTime': '2 weeks ago',
      'likes': '45K',
    },
    {
      'image': 'https://i.ytimg.com/vi/7NOSDKb0HlU/maxresdefault.jpg',
      'title': 'Relaxing Piano Music',
      'author': 'Soothing Relaxation',
      'videoUrl': 'assets\video\videoplayback.mp4',
      'description': 'Relaxing lofi hip hop music for studying, working, and relaxing.',
      'views': '1.2M views',
      'uploadTime': '2 weeks ago',
      'likes': '45K',
    },
    {
      'image': 'https://i.ytimg.com/vi/1ZYbU82GVz4/maxresdefault.jpg',
      'title': 'Deep Focus Music',
      'author': 'Yellow Brick Cinema',
      'videoUrl': 'assets\video\videoplayback.mp4',
      'description': 'Relaxing lofi hip hop music for studying, working, and relaxing.',
      'views': '1.2M views',
      'uploadTime': '2 weeks ago',
      'likes': '45K',
    },
    {
      'image': 'https://i.ytimg.com/vi/a3Z7zEc7AXQ/maxresdefault.jpg',
      'title': 'Jazz for Work',
      'author': 'Coffee Shop Jazz',
      'videoUrl': 'assets\video\videoplayback.mp4',
      'description': 'Relaxing lofi hip hop music for studying, working, and relaxing.',
      'views': '1.2M views',
      'uploadTime': '2 weeks ago',
      'likes': '45K',
    },
  ];

  static final List<Map<String, String>> _popularContents = [
    {
      'image': 'https://i.ytimg.com/vi/n61ULEU7CO0/maxresdefault.jpg',
      'title': 'Morning Meditation',
      'author': 'The Honest Guys',
      'videoUrl': 'assets\video\videoplayback.mp4',
      'description': 'Relaxing lofi hip hop music for studying, working, and relaxing.',
      'views': '1.2M views',
      'uploadTime': '2 weeks ago',
      'likes': '45K',
    },
    {
      'image': 'https://i.ytimg.com/vi/inpok4MKVLM/maxresdefault.jpg',
      'title': 'Sleep Music',
      'author': 'Relaxing White Noise',
      'videoUrl': 'assets\video\videoplayback.mp4',
      'description': 'Relaxing lofi hip hop music for studying, working, and relaxing.',
      'views': '1.2M views',
      'uploadTime': '2 weeks ago',
      'likes': '45K',
    },
    {
      'image': 'https://i.ytimg.com/vi/1HVM0PPUKnw/maxresdefault.jpg',
      'title': 'Yoga Music',
      'author': 'Yellow Brick Cinema',
      'videoUrl': 'assets\video\videoplayback.mp4',
      'description': 'Relaxing lofi hip hop music for studying, working, and relaxing.',
      'views': '1.2M views',
      'uploadTime': '2 weeks ago',
      'likes': '45K',
    },
    {
      'image': 'https://i.ytimg.com/vi/Xxq6q1eGQnI/maxresdefault.jpg',
      'title': 'Nature Sounds',
      'author': 'Nature Soundscapes',
      'videoUrl': 'assets\video\videoplayback.mp4',
      'description': 'Relaxing lofi hip hop music for studying, working, and relaxing.',
      'views': '1.2M views',
      'uploadTime': '2 weeks ago',
      'likes': '45K',
    },
  ];

  static final List<Map<String, String>> _relaxationContents = [
    {
      'image': 'https://i.ytimg.com/vi/4Bs0qUB3BHQ/maxresdefault.jpg',
      'title': 'Guided Meditation',
      'author': 'Jason Stephenson',
      'videoUrl': 'assets\video\videoplayback.mp4',
      'description': 'Relaxing lofi hip hop music for studying, working, and relaxing.',
      'views': '1.2M views',
      'uploadTime': '2 weeks ago',
      'likes': '45K',
    },
    {
      'image': 'https://i.ytimg.com/vi/86m4RC_ADEY/maxresdefault.jpg',
      'title': 'Stress Relief Music',
      'author': 'Meditation Relax',
      'videoUrl': 'assets\video\videoplayback.mp4',
      'description': 'Relaxing lofi hip hop music for studying, working, and relaxing.',
      'views': '1.2M views',
      'uploadTime': '2 weeks ago',
      'likes': '45K',
    },
    {
      'image': 'https://i.ytimg.com/vi/2OEL4P1Rz04/maxresdefault.jpg',
      'title': 'Calm Piano Music',
      'author': 'Relaxing Music',
      'videoUrl': 'assets\video\videoplayback.mp4',
      'description': 'Relaxing lofi hip hop music for studying, working, and relaxing.',
      'views': '1.2M views',
      'uploadTime': '2 weeks ago',
      'likes': '45K',
    },
    {
      'image': 'https://i.ytimg.com/vi/z3U0udLH974/maxresdefault.jpg',
      'title': 'Healing Music',
      'author': 'Sleep Easy Relax',
      'videoUrl': 'assets\video\videoplayback.mp4',
      'description': 'Relaxing lofi hip hop music for studying, working, and relaxing.',
      'views': '1.2M views',
      'uploadTime': '2 weeks ago',
      'likes': '45K',
    },
  ];
}