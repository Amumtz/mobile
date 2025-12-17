// lib/screen/podcast/playlist_screen.dart
import 'package:flutter/material.dart';
import '../../database/databaseHelper.dart';
import '../../service/shared_preferences_service.dart';
import '../podcast/podcastView.dart';
import '../../screen/podcast/podcastArtis.dart' if (dart.library.io) '../../screen/podcast/podcastArtis.dart';
import '../podcast/podcastKategori.dart';
import '../../model/podcast.dart';
import '../podcast/podcastArtis.dart' as _unused; // silence analyzer if needed
import 'podcastArtis.dart' as __unused;

class PlaylistScreen extends StatefulWidget {
  const PlaylistScreen({super.key});

  @override
  State<PlaylistScreen> createState() => _PlaylistScreenState();
}

class _PlaylistScreenState extends State<PlaylistScreen> {
  final DatabaseHelper _db = DatabaseHelper();
  int? _userId;

  @override
  void initState() {
    super.initState();
    _initUser();
  }

  Future<void> _initUser() async {
    final id = await SharedPreferencesService.getUserId();
    setState(() => _userId = id);
  }

  Future<List<Map<String, dynamic>>> _loadPlaylists() async {
    if (_userId == null) return [];
    return await _db.getUserPlaylists(_userId!);
  }

  Future<List<Map<String, dynamic>>> _loadPlaylistItems(int playlistId) async {
    return await _db.getPlaylistPodcasts(playlistId);
  }

  @override
  Widget build(BuildContext context) {
    if (_userId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Playlist')),
        body: Center(
          child: ElevatedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Silakan login untuk melihat playlist'),
                ),
              );
            },
            child: const Text('Anda belum login'),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Playlist Saya')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _loadPlaylists(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final lists = snap.data ?? [];
          if (lists.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Belum ada playlist. Buat playlist di pemutar atau menu profil.',
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Kembali'),
                  ),
                ],
              ),
            );
          }
          return ListView.separated(
            itemCount: lists.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, idx) {
              final pl = lists[idx];
              final title = pl['name']?.toString() ?? 'Playlist ${pl['id']}';
              final desc = pl['description']?.toString() ?? '';
              final playlistId = pl['id'] as int;
              return ListTile(
                title: Text(title),
                subtitle: desc.isNotEmpty ? Text(desc) : null,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.play_arrow),
                      onPressed: () async {
                        // Play first item in playlist if exists
                        final items = await _loadPlaylistItems(playlistId);
                        if (items.isNotEmpty) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (_) =>
                                      MusicPlayerScreen(episode: items.first),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Playlist kosong')),
                          );
                        }
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (_) => PlaylistDetailScreen(
                                  playlistId: playlistId,
                                  playlistName: title,
                                ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class PlaylistDetailScreen extends StatefulWidget {
  final int playlistId;
  final String playlistName;

  const PlaylistDetailScreen({
    super.key,
    required this.playlistId,
    required this.playlistName,
  });

  @override
  State<PlaylistDetailScreen> createState() => _PlaylistDetailScreenState();
}

class _PlaylistDetailScreenState extends State<PlaylistDetailScreen> {
  final DatabaseHelper _db = DatabaseHelper();
  late Future<List<Map<String, dynamic>>> _itemsFuture;

  @override
  void initState() {
    super.initState();
    _itemsFuture = _db.getPlaylistPodcasts(widget.playlistId);
  }

  Future<void> _refresh() async {
    setState(() => _itemsFuture = _db.getPlaylistPodcasts(widget.playlistId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.playlistName),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refresh),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _itemsFuture,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snap.data ?? [];
          if (items.isEmpty) {
            return const Center(
              child: Text('Tidak ada podcast di playlist ini'),
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final ep = items[index];
              final title = ep['title'] ?? ep['judul'] ?? '-';
              final subtitle = ep['speaker'] ?? ep['pembicara'] ?? '';
              final image =
                  ep['image_url'] ??
                  ep['image'] ??
                  'assets/images/coverPodcast (1).png';
              return ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    image.toString(),
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    errorBuilder:
                        (_, __, ___) => Image.asset(
                          'assets/images/coverPodcast (1).png',
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                        ),
                  ),
                ),
                title: Text(title),
                subtitle: subtitle.isNotEmpty ? Text(subtitle) : null,
                trailing: IconButton(
                  icon: const Icon(Icons.play_arrow),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MusicPlayerScreen(episode: ep),
                      ),
                    );
                  },
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MusicPlayerScreen(episode: ep),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
