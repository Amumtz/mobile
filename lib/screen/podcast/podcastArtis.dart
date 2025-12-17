import 'package:flutter/material.dart';
import '../../model/podcast.dart';
import '../../database/dummy_podcast.dart';
import 'podcastView.dart';
import '../../widgets/bottom_nav_bar.dart';

class ArtistDetailScreen extends StatefulWidget {
  final Podcast podcast;
  const ArtistDetailScreen({super.key, required this.podcast});

  @override
  State<ArtistDetailScreen> createState() => _ArtistDetailScreenState();
}

class _ArtistDetailScreenState extends State<ArtistDetailScreen> {
  late Future<List<Podcast>> _episodesFuture;

  @override
  void initState() {
    super.initState();
    // Ambil dummy podcast list segera (synchronous), bungkus jadi Future
    _episodesFuture = Future.value(DummyPodcastData.getAllPodcasts());
  }

  String get artistName => widget.podcast.title;
  String get artistImage => widget.podcast.imageUrl;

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
                  // Gunakan asset image dari model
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
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '1.2M Pendengar Bulanan',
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
                        backgroundColor: const Color(0xFF7AD8FE),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      child: const Text(
                        'Ikuti',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    icon: const Icon(Icons.more_vert),
                    onPressed: () {},
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    icon: const Icon(Icons.shuffle),
                    color: const Color(0xFF7AD8FE),
                    iconSize: 30,
                    onPressed: () {},
                  ),
                  const SizedBox(width: 10),
                  Container(
                    decoration: const BoxDecoration(
                      color: Color(0xFF7AD8FE),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.play_arrow),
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
            child: FutureBuilder<List<Podcast>>(
              future: _episodesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  );
                } else if (snapshot.hasError) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: Text('Gagal memuat episode')),
                  );
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: Text('Tidak ada episode podcast')),
                  );
                }

                final episodes = snapshot.data!;
                return ListView.separated(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: episodes.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (context, index) {
                    final episode = episodes[index];
                    return _buildEpisodeItem(
                      episode: episode,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) =>
                                    MusicPlayerScreen(episode: episode.toMap()),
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
      bottomNavigationBar: const BottomNavBar(currentIndex: 1),
    );
  }

  Widget _buildEpisodeItem({required Podcast episode, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            image: DecorationImage(
              image: AssetImage(episode.imageUrl),
              fit: BoxFit.cover,
            ),
          ),
        ),
        title: Text(
          episode.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              '${episode.publishDate} • Audio tersedia',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.person, size: 12, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  episode.speaker,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.more_vert),
          onPressed: () {
            _showEpisodeOptions(context, episode);
          },
        ),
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

  void _showEpisodeOptions(BuildContext context, Podcast episode) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.playlist_add),
                title: const Text('Tambahkan ke Playlist'),
                onTap: () {
                  Navigator.pop(context);
                  _showPlaylistDialog(context, episode.id);
                },
              ),
              ListTile(
                leading: Icon(
                  episode.isFavorite ? Icons.favorite : Icons.favorite_border,
                ),
                title: Text(
                  episode.isFavorite
                      ? 'Hapus dari Favorit'
                      : 'Tambahkan ke Favorit',
                ),
                onTap: () {
                  // toggle favorite pada Dummy data
                  DummyPodcastData.toggleFavorite(
                    episode.id,
                    !episode.isFavorite,
                  );
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        episode.isFavorite
                            ? 'Dihapus dari favorit'
                            : 'Ditambahkan ke favorit',
                      ),
                    ),
                  );
                  // refresh list
                  setState(() {
                    _episodesFuture = Future.value(
                      DummyPodcastData.getAllPodcasts(),
                    );
                  });
                },
              ),
              ListTile(
                leading: const Icon(Icons.download),
                title: const Text('Download'),
                onTap: () {
                  Navigator.pop(context);
                  // Implement download if needed
                },
              ),
              ListTile(
                leading: const Icon(Icons.share),
                title: const Text('Bagikan'),
                onTap: () {
                  Navigator.pop(context);
                  // Implement share if needed
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showPlaylistDialog(BuildContext context, int podcastId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Tambah ke Playlist'),
          content: const Text('Fitur playlist belum diimplementasikan.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }
}
