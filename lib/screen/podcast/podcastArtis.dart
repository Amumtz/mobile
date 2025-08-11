import 'package:flutter/material.dart';
import 'package:harmonease/screen/profile/profile_screen.dart';
import 'package:harmonease/screen/beranda/beranda_screen.dart';
import 'podcastKategori.dart';
import 'podcastView.dart';
import '../../services/api_service.dart';

class ArtistDetailScreen extends StatefulWidget {
  final Podcast podcast;
  const ArtistDetailScreen({super.key, required this.podcast});

  @override
  State<ArtistDetailScreen> createState() => _ArtistDetailScreenState();
}

class _ArtistDetailScreenState extends State<ArtistDetailScreen> {
  late Future<List<dynamic>> _episodesFuture;

  // Ganti sesuai IP/backend kamu
  static const String BASE_URL = "http://10.0.2.2:8000";

  @override
  void initState() {
    super.initState();
    _episodesFuture = ApiService().fetchPodcast();
  }

  String get artistName => widget.podcast.title;
  String get monthlyListeners => "1.2M Pendengar Bulanan";
  String get artistImage => widget.podcast.imageAsset;

  // Helper untuk ambil url image dari API
  String getImageUrl(String? image) {
    if (image == null || image.isEmpty) {
      return 'assets/images/thumbnail episode.png';
    }
    if (image.startsWith('http')) return image;
    return "$BASE_URL/image/$image";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Gambar artis, GUNAKAN asset (bukan dari API) untuk header
                  Image.asset(artistImage, fit: BoxFit.cover),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withOpacity(0.7),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 20,
                    left: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          artistName,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          monthlyListeners,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF7AD8FE),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 10),
                      ),
                      child: Text(
                        'Ikuti',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  IconButton(icon: Icon(Icons.more_vert), onPressed: () {}),
                  SizedBox(width: 10),
                  IconButton(
                    icon: Icon(Icons.shuffle),
                    color: Color(0xFF7AD8FE),
                    iconSize: 30,
                    onPressed: () {},
                  ),
                  SizedBox(width: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: Color(0xFF7AD8FE),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: Icon(Icons.play_arrow),
                      color: Colors.white,
                      iconSize: 30,
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: FutureBuilder<List<dynamic>>(
              future: _episodesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  );
                } else if (snapshot.hasError) {
                  return Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(child: Text('Gagal memuat episode')),
                  );
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(child: Text('Tidak ada episode podcast')),
                  );
                }
                // TAMPILKAN SEMUA EPISODE TANPA FILTER
                final episodes = snapshot.data!;
                return ListView.separated(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: episodes.length,
                  separatorBuilder: (_, __) => Divider(),
                  itemBuilder: (context, index) {
                    final episode = episodes[index];
                    return _buildEpisodeItem(
                      episode: episode,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MusicPlayerScreen(
                              episode: episode,
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNavigationBar(context),
    );
  }

  Widget _buildEpisodeItem({required dynamic episode, VoidCallback? onTap}) {
    // Gunakan image dari URL Laravel, fallback ke asset jika kosong
    final imageUrl = getImageUrl(episode['image']);
    final imgProvider = imageUrl.startsWith('http')
        ? NetworkImage(imageUrl)
        : AssetImage(imageUrl) as ImageProvider;

    return GestureDetector(
      onTap: onTap,
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            image: DecorationImage(
              image: imgProvider,
              fit: BoxFit.cover,
            ),
          ),
        ),
        title: Text(
          episode['judul'] ?? '-',
          style: TextStyle(fontWeight: FontWeight.w600),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4),
            Text(
              (episode['tgl_publikasi'] ?? '') + (episode['audio'] != null ? ' • Audio tersedia' : ''),
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.person, size: 12, color: Colors.grey),
                SizedBox(width: 4),
                Text(
                  episode['pembicara'] ?? '',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
        trailing: IconButton(icon: Icon(Icons.more_vert), onPressed: () {}),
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
          ),
          _buildBottomNavItem(
            iconUrl:
                'https://storage.googleapis.com/codeless-app.appspot.com/uploads%2Fimages%2F0Rvjcy1OR9Q_Wgp2LFGg%2Fcdc176ab-0d0a-4c01-8da3-c0bb4ad5feed.png',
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