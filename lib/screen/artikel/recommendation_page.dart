import 'package:flutter/material.dart';
import '../beranda/beranda_screen.dart';
import 'package:harmonease/screen/profile/profile_screen.dart';
import '../podcast/podcastKategori.dart';

class RecommendationPage extends StatelessWidget {
  const RecommendationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF5F9),
      bottomNavigationBar: _buildBottomNavigationBar(context),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: false,
              floating: false,
              expandedHeight: 200,
              backgroundColor: Colors.transparent,
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      'assets/images/Rectangle 9.png',
                      fit: BoxFit.cover,
                    ),
                    Container(color: Colors.black.withOpacity(0.25)),
                    Positioned(
                      top: 16,
                      left: 8,
                      right: 8,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.7),
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              icon: const Icon(
                                Icons.arrow_back,
                                color: Colors.black,
                              ),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                "Rekomendasi Tempat untuk\nKesehatan Mental yang Lebih Baik",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: Colors.white,
                                  shadows: [
                                    Shadow(
                                      blurRadius: 6,
                                      color: Colors.black54,
                                      offset: Offset(1, 1),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              automaticallyImplyLeading: false,
              toolbarHeight: 0, // hide default toolbar
            ),
            SliverToBoxAdapter(
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  // Main Categories
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Expanded(
                          child: MainCategoryCard(
                            imagePath: 'assets/images/Group 867.png',
                            title: 'Kawasan Terapi Alam',
                            description:
                                'Tempat yang cocok untuk menenangkan pikiran dan membantu pemulihan kesehatan mental secara alami.',
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: MainCategoryCard(
                            imagePath: 'assets/images/Group 868.png',
                            title: 'Tempat Sejarah dan Budaya',
                            description:
                                'Berisi nilai budaya dan sejarah yang mendalam dan menenangkan.',
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: MainCategoryCard(
                            imagePath: 'assets/images/Rectangle 928.png',
                            title: 'Taman Rekreasi',
                            description:
                                'Tempat santai di tengah kota untuk refleksi dan relaksasi.',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    child: Align(
                      alignment: Alignment.center,
                      child: Text(
                        "LAINNYA",
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Popular Recommendations
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: PopularPlaces(),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MainCategoryCard extends StatelessWidget {
  final String imagePath;
  final String title;
  final String description;

  const MainCategoryCard({
    super.key,
    required this.imagePath,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 250,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              child: Image.asset(
                imagePath,
                height: 100,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Expanded(
                      child: Text(
                        description,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Selengkapnya",
                      style: TextStyle(
                        color: Colors.blue.shade400,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PopularPlaces extends StatelessWidget {
  const PopularPlaces({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> places = [
      {'image': 'assets/images/Rectangle 928.png', 'title': 'Karimun Jawa'},
      {'image': 'assets/images/Group 867.png', 'title': 'Labuan Bajo'},
      {'image': 'assets/images/Rectangle 932.png', 'title': 'Banda Neira'},
      {
        'image': 'assets/images/Group 868.png',
        'title': 'Taman Safari Indonesia',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: const [
            Expanded(
              child: Text(
                "Rekomendasi tempat wisata populer",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Colors.black,
                ),
              ),
            ),
            Text(
              "Selengkapnya",
              style: TextStyle(fontSize: 12, color: Colors.blue),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 120,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: places.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    Image.asset(
                      places[index]['image']!,
                      width: 150,
                      height: 120,
                      fit: BoxFit.cover,
                    ),
                    Container(
                      width: 150,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      color: Colors.black.withOpacity(0.4),
                      child: Text(
                        places[index]['title']!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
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
          isActive: true,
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
          onTap: () {},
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
  required Null Function() onTap,
}) {
  return Container(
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
      color: isActive ? const Color(0xFF7AD8FE) : Colors.black.withOpacity(0.6),
    ),
  );
}
