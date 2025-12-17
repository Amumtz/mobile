// file: lib/screen/video/videoKategori.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../screen/profile/profile_screen.dart';
import '../../screen/beranda/beranda_screen.dart';
import '../../service/videoService.dart'; // Ganti ini
import 'videoView.dart';
import '../podcast/podcastKategori.dart';
import '../konsultasi/daftarpsikolog.dart';
import '../../model/video.dart';
import '../../widgets/bottom_nav_bar.dart';

class VideoKategoriPage extends StatefulWidget {
  const VideoKategoriPage({super.key});

  @override
  State<VideoKategoriPage> createState() => _VideoKategoriPageState();
}

class _VideoKategoriPageState extends State<VideoKategoriPage> {
  late Future<List<Map<String, dynamic>>> _videosFuture;
  final VideoService _videoService = VideoService();
  String _selectedCategory = 'Semua';
  List<String> _categories = [];

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _loadVideos();
  }

  Future<void> _loadCategories() async {
    final categories = await _videoService.getCategories();
    setState(() {
      _categories = categories;
    });
  }

  void _loadVideos() {
    setState(() {
      if (_selectedCategory == 'Semua') {
        _videosFuture = _videoService.getAllVideos();
      } else {
        _videosFuture = _videoService.getVideosByCategory(_selectedCategory);
      }
    });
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
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: () {
              _showSearchDialog(context);
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 5,
            right: 0,
            bottom:
                MediaQuery.of(context).padding.bottom +
                88, // space for bottom nav
          ),
          child: Column(
            children: [
              // Categories Chips
              SizedBox(
                height: 50,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: _buildCategoryChips(),
                ),
              ),

              // Content Sections
              _buildContentSection(
                context,
                title: 'Rekomendasi untuk Anda',
                future: _videosFuture,
              ),

              _buildContentSection(
                context,
                title: 'Populer Hari Ini',
                future: _videoService.getPopularVideos(limit: 6),
              ),

              _buildContentSection(
                context,
                title: 'Relaksasi & Meditasi',
                future: _videoService.getVideosByCategory('Meditasi'),
              ),

              // bottom spacing to make sure content isn't tight to the end
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 0),
    );
  }

  List<Widget> _buildCategoryChips() {
    final chips = <Widget>[const SizedBox(width: 12)];

    for (var category in _categories) {
      final isActive = category == _selectedCategory;
      chips.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: ChoiceChip(
            label: Text(category),
            selected: isActive,
            selectedColor: const Color(0xFF7AD8FE),
            labelStyle: TextStyle(
              color: isActive ? Colors.white : Colors.black,
            ),
            onSelected: (selected) {
              setState(() {
                _selectedCategory = category;
                _loadVideos();
              });
            },
          ),
        ),
      );
    }

    chips.add(const SizedBox(width: 12));
    return chips;
  }

  Widget _buildContentSection(
    BuildContext context, {
    required String title,
    required Future<List<Map<String, dynamic>>> future,
  }) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingSection(title);
        }

        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return Container(); // Return empty container if no data
        }

        final contents = snapshot.data!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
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
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) =>
                                  VideoPlayerScreen(video: contents[index]),
                        ),
                      );
                    },
                    child: _buildContentCard(contents[index]),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLoadingSection(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 3,
            itemBuilder: (context, index) {
              return Container(
                width: 160,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 120,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.grey[300],
                      ),
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                    const SizedBox(height: 8),
                    Container(height: 12, width: 120, color: Colors.grey[300]),
                    const SizedBox(height: 4),
                    Container(height: 10, width: 80, color: Colors.grey[300]),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildContentCard(Map<String, dynamic> content) {
    final thumbnail = content['thumbnail_url'] ?? content['thumbnail'] ?? '';
    final title = content['title'] ?? content['judul'] ?? '';
    final category = content['category'] ?? '';
    final duration = content['duration'] ?? '';
    final views = content['views'] ?? 0;

    return Container(
      width: 160,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child:
                    thumbnail.startsWith('http')
                        ? Image.network(
                          thumbnail,
                          height: 120,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              height: 120,
                              width: double.infinity,
                              color: Colors.grey[300],
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            );
                          },
                        )
                        : Image.asset(
                          thumbnail,
                          height: 120,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
              ),
              if (duration.isNotEmpty)
                Positioned(
                  bottom: 4,
                  right: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      duration,
                      style: const TextStyle(fontSize: 10, color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            category,
            style: TextStyle(fontSize: 10, color: Colors.grey[600]),
          ),
          const SizedBox(height: 2),
          Text(
            '$views views',
            style: TextStyle(fontSize: 10, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  void _showSearchDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Cari Video'),
          content: TextField(
            decoration: const InputDecoration(
              hintText: 'Masukkan judul atau kata kunci',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (query) async {
              if (query.isNotEmpty) {
                final results = await _videoService.searchVideos(query);
                Navigator.pop(context);
                _showSearchResults(context, results, query);
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
          ],
        );
      },
    );
  }

  void _showSearchResults(
    BuildContext context,
    List<Map<String, dynamic>> results,
    String query,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.8,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Hasil Pencarian: "$query"',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child:
                    results.isEmpty
                        ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.search_off,
                                size: 60,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Tidak ditemukan video dengan kata kunci "$query"',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[600],
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        )
                        : GridView.builder(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 8,
                                mainAxisSpacing: 8,
                                childAspectRatio: 0.8,
                              ),
                          itemCount: results.length,
                          itemBuilder: (context, index) {
                            final video = results[index];
                            return GestureDetector(
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) =>
                                            VideoPlayerScreen(video: video),
                                  ),
                                );
                              },
                              child: _buildContentCard(video),
                            );
                          },
                        ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Widget _buildBottomNavigationBar(BuildContext context) {
  //   return Container(
  //     height: 70,
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       boxShadow: [
  //         BoxShadow(
  //           color: Colors.black.withOpacity(0.1),
  //           blurRadius: 10,
  //           offset: const Offset(0, -2),
  //         ),
  //       ],
  //     ),
  //     child: Row(
  //       mainAxisAlignment: MainAxisAlignment.spaceAround,
  //       children: [
  //         _buildBottomNavItem(
  //           iconUrl:
  //               'https://storage.googleapis.com/codeless-app.appspot.com/uploads%2Fimages%2F0Rvjcy1OR9Q_Wgp2LFGg%2Fd1a72f7d-cf4b-4309-b718-0274934e3f8a.png',
  //           isActive: false,
  //           onTap: () {
  //             Navigator.pushAndRemoveUntil(
  //               context,
  //               MaterialPageRoute(builder: (context) => Beranda()),
  //               (route) => false,
  //             );
  //           },
  //         ),
  //         _buildBottomNavItem(
  //           iconUrl:
  //               'https://storage.googleapis.com/codeless-app.appspot.com/uploads%2Fimages%2F0Rvjcy1OR9Q_Wgp2LFGg%2Ff876840a-c4a4-41ae-b2c9-68f6c124ec37.png',
  //           onTap: () {
  //             Navigator.pushAndRemoveUntil(
  //               context,
  //               MaterialPageRoute(builder: (context) => DiscoverPage()),
  //               (route) => false,
  //             );
  //           },
  //         ),
  //         _buildBottomNavItem(
  //           iconUrl:
  //               'https://storage.googleapis.com/codeless-app.appspot.com/uploads%2Fimages%2F0Rvjcy1OR9Q_Wgp2LFGg%2Fcdc176ab-0d0a-4c01-8da3-c0bb4ad5feed.png',
  //           isActive: true,
  //           onTap: () {
  //             // Stay on video page
  //           },
  //         ),
  //         _buildBottomNavItem(
  //           iconUrl:
  //               'https://storage.googleapis.com/codeless-app.appspot.com/uploads%2Fimages%2F0Rvjcy1OR9Q_Wgp2LFGg%2Fd2702d87-6748-4e72-bd4e-4f5147b8cedf.png',
  //           onTap: () {
  //             Navigator.pushAndRemoveUntil(
  //               context,
  //               MaterialPageRoute(builder: (context) => ProfileScreen()),
  //               (route) => false,
  //             );
  //           },
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // Widget _buildBottomNavItem({
  //   required String iconUrl,
  //   bool isActive = false,
  //   VoidCallback? onTap,
  // }) {
  //   return GestureDetector(
  //     onTap: onTap,
  //     child: Container(
  //       padding: const EdgeInsets.all(12),
  //       decoration: BoxDecoration(
  //         color: isActive
  //             ? const Color(0xFF7AD8FE).withOpacity(0.2)
  //             : Colors.transparent,
  //         borderRadius: BorderRadius.circular(12),
  //       ),
  //       child: Image.network(
  //         iconUrl,
  //         width: 24,
  //         height: 24,
  //         color: isActive
  //             ? const Color(0xFF7AD8FE)
  //             : Colors.black.withOpacity(0.6),
  //       ),
  //     ),
  //   );
  // }
}
