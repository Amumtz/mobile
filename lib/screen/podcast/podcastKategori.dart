import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:harmonease/screen/profile/profile_screen.dart';
import 'package:harmonease/screen/beranda/beranda_screen.dart';
import 'podcastArtis.dart';

class DiscoverPage extends StatefulWidget {
  @override
  _DiscoverPageState createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: _buildHeader(),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 24),
                      _buildCategoriesSection(),
                      const SizedBox(height: 16),
                      _buildPopularPodcastsSection(),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(context),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Discover',
              style: GoogleFonts.kanit(
                color: const Color(0xFF1A1A1A).withOpacity(0.7),
                fontSize: 14,
              ),
            ),
            Text(
              'Podcasts',
              style: GoogleFonts.kanit(
                color: const Color(0xFF1A1A1A),
                fontSize: 28,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.all(12),
          child: const Icon(
            Icons.search,
            color: Color(0xFF1A1A1A),
            size: 24,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoriesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Categories',
          style: GoogleFonts.kanit(
            color: const Color(0xFF1A1A1A),
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: EdgeInsets.only(
                  right: index == categories.length - 1 ? 0 : 12,
                ),
                child: HorizontalCategoryCard(category: categories[index]),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPopularPodcastsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Popular Podcasts',
          style: GoogleFonts.kanit(
            color: const Color(0xFF1A1A1A),
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.72,
          ),
          itemCount: popularPodcasts.length,
          itemBuilder: (context, index) {
            return PodcastGridCard(
              podcast: popularPodcasts[index],
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ArtistDetailScreen(podcast: popularPodcasts[index]),
                  ),
                );
              },
            );
          },
        ),
      ],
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
            iconUrl: 'https://storage.googleapis.com/codeless-app.appspot.com/uploads%2Fimages%2F0Rvjcy1OR9Q_Wgp2LFGg%2Fd1a72f7d-cf4b-4309-b718-0274934e3f8a.png',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => Beranda()),
              );
            },
          ),
          _buildBottomNavItem(
            iconUrl: 'https://storage.googleapis.com/codeless-app.appspot.com/uploads%2Fimages%2F0Rvjcy1OR9Q_Wgp2LFGg%2Ff876840a-c4a4-41ae-b2c9-68f6c124ec37.png',
            isActive: true,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => DiscoverPage()),
              );
            },
          ),
          _buildBottomNavItem(
            iconUrl: 'https://storage.googleapis.com/codeless-app.appspot.com/uploads%2Fimages%2F0Rvjcy1OR9Q_Wgp2LFGg%2Fcdc176ab-0d0a-4c01-8da3-c0bb4ad5feed.png',
          ),
          _buildBottomNavItem(
            iconUrl: 'https://storage.googleapis.com/codeless-app.appspot.com/uploads%2Fimages%2F0Rvjcy1OR9Q_Wgp2LFGg%2Fd2702d87-6748-4e72-bd4e-4f5147b8cedf.png',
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
          color: isActive
              ? const Color(0xFF7AD8FE).withOpacity(0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Image.network(
          iconUrl,
          width: 24,
          height: 24,
          color: isActive
              ? const Color(0xFF7AD8FE)
              : Colors.black.withOpacity(0.6),
        ),
      ),
    );
  }
}

// --- Supporting Classes & Data ---
class Category {
  final String title;
  final IconData icon;
  final Color color;

  Category({
    required this.title,
    required this.icon,
    required this.color,
  });
}

class Podcast {
  final String title;
  final String author;
  final String imageAsset;
  final String duration;

  Podcast({
    required this.title,
    required this.author,
    required this.imageAsset,
    required this.duration,
  });
}

final List<Category> categories = [
  Category(
    title: 'Pengembangan Diri',
    icon: Icons.mic,
    color: const Color(0xFF6C56F9),
  ),
  Category(
    title: 'Personal Stories',
    icon: Icons.chat_bubble,
    color: const Color(0xFFF95C56),
  ),
  Category(
    title: 'Wawasan Klinis',
    icon: Icons.music_note,
    color: const Color(0xFF56A3F9),
  ),
  Category(
    title: 'Konseling Ringan',
    icon: Icons.self_improvement,
    color: const Color(0xFF56F9A3),
  ),
  Category(
    title: 'Mindfulness',
    icon: Icons.health_and_safety,
    color: const Color(0xFFF9A356),
  ),
  Category(
    title: 'Interpersonal',
    icon: Icons.nightlight,
    color: const Color(0xFFA356F9),
  ),
];

final List<Podcast> popularPodcasts = [
  Podcast(
    title: 'Cerita Sore',
    author: 'Tech Talks',
    imageAsset: 'assets/images/coverPodcast (1).png',
    duration: '45 min',
  ),
  Podcast(
    title: 'Nada Dalam Kepala',
    author: 'Business Daily',
    imageAsset: 'assets/images/coverPodcast (2).png',
    duration: '32 min',
  ),
  Podcast(
    title: 'Mindfulness',
    author: 'Health & Wellness',
    imageAsset: 'assets/images/coverPodcast (3).png',
    duration: '28 min',
  ),
  Podcast(
    title: 'Space Exploration',
    author: 'Science Today',
    imageAsset: 'assets/images/coverPodcast (4).png',
    duration: '52 min',
  ),
  Podcast(
    title: 'Cerita Sore 2',
    author: 'Tech Talks',
    imageAsset: 'assets/images/coverPodcast (5).png',
    duration: '38 min',
  ),
  Podcast(
    title: 'Nada Dalam Kepala 2',
    author: 'Business Daily',
    imageAsset: 'assets/images/coverPodcast (1).png',
    duration: '41 min',
  ),
];

class HorizontalCategoryCard extends StatelessWidget {
  final Category category;

  const HorizontalCategoryCard({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100,
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: category.color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(8),
                  child: Icon(
                    category.icon,
                    color: category.color,
                    size: 20,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  category.title,
                  style: GoogleFonts.kanit(
                    color: const Color(0xFF1A1A1A),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PodcastGridCard extends StatelessWidget {
  final Podcast podcast;
  final VoidCallback? onTap;

  const PodcastGridCard({
    super.key,
    required this.podcast,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 1,
              child: Image.asset(
                podcast.imageAsset,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            podcast.title,
            style: GoogleFonts.kanit(
              color: const Color(0xFF1A1A1A),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            podcast.author,
            style: GoogleFonts.kanit(
              color: const Color(0xFF1A1A1A).withOpacity(0.7),
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Icon(
                Icons.access_time,
                color: const Color(0xFF1A1A1A).withOpacity(0.5),
                size: 10,
              ),
              const SizedBox(width: 4),
              Text(
                podcast.duration,
                style: GoogleFonts.kanit(
                  color: const Color(0xFF1A1A1A).withOpacity(0.5),
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}