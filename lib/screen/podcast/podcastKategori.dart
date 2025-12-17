// podcastKategori.dart (ubah bagian yang menggunakan Podcast)
import '../../model/podcast.dart';
import '../../database/dummy_podcast.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'podcastArtis.dart';
import '../../widgets/bottom_nav_bar.dart';

class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
      bottomNavigationBar: const BottomNavBar(currentIndex: 1),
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
    final allPodcasts = DummyPodcastData.getAllPodcasts();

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
          itemCount: allPodcasts.length,
          itemBuilder: (context, index) {
            final podcast = allPodcasts[index];
            return PodcastGridCard(
              podcast: podcast,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ArtistDetailScreen(podcast: podcast),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}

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
                  child: Icon(category.icon, color: category.color, size: 20),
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

// Update PodcastGridCard untuk menerima model Podcast
class PodcastGridCard extends StatelessWidget {
  final Podcast podcast; // Ubah tipe
  final VoidCallback? onTap;

  const PodcastGridCard({super.key, required this.podcast, this.onTap});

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
              child: Image.asset(podcast.imageUrl, fit: BoxFit.cover),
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
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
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

// --- Category helper used by _buildCategoriesSection() ---
class Category {
  final String title;
  final IconData icon;
  final Color color;

  Category({required this.title, required this.icon, required this.color});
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
