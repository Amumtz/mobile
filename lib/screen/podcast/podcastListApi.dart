import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

// Model untuk Podcast Channel (dummy)
class PodcastChannel {
  final int id;
  final String nama;
  final String gambar;

  PodcastChannel({
    required this.id,
    required this.nama,
    required this.gambar,
  });
}

// Model untuk Podcast Episode
class PodcastEpisode {
  final int id;
  final String judul;
  final String pembicara;
  final String audio;
  final String image;
  final String tglPublikasi;

  PodcastEpisode({
    required this.id,
    required this.judul,
    required this.pembicara,
    required this.audio,
    required this.image,
    required this.tglPublikasi,
  });

  factory PodcastEpisode.fromJson(Map<String, dynamic> json) {
    return PodcastEpisode(
      id: json['id'],
      judul: json['judul'],
      pembicara: json['pembicara'],
      audio: json['audio'],
      image: json['image'],
      tglPublikasi: json['tgl_publikasi'],
    );
  }
}

// Dummy data channel
final List<PodcastChannel> dummyChannels = [
  PodcastChannel(
    id: 1,
    nama: 'Ngobrol Santai',
    gambar: 'https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?auto=format&fit=crop&w=400&q=80',
  ),
  PodcastChannel(
    id: 2,
    nama: 'Tech Talk',
    gambar: 'https://images.unsplash.com/photo-1465101046530-73398c7f28ca?auto=format&fit=crop&w=400&q=80',
  ),
  PodcastChannel(
    id: 3,
    nama: 'Cerita Malam',
    gambar: 'https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=400&q=80',
  ),
];

class PodcastApiChannelListScreen extends StatelessWidget {
  const PodcastApiChannelListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Podcast Channel'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: ListView.builder(
        itemCount: dummyChannels.length,
        itemBuilder: (context, index) {
          final channel = dummyChannels[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PodcastChannelDetailScreen(channel: channel),
                ),
              );
            },
            child: Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    channel.gambar,
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (c, o, s) => Container(
                      width: 60,
                      height: 60,
                      color: Colors.grey[300],
                      child: const Icon(Icons.podcasts, color: Colors.grey),
                    ),
                  ),
                ),
                title: Text(channel.nama, style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          );
        },
      ),
    );
  }
}

class PodcastChannelDetailScreen extends StatefulWidget {
  final PodcastChannel channel;
  const PodcastChannelDetailScreen({Key? key, required this.channel}) : super(key: key);

  @override
  State<PodcastChannelDetailScreen> createState() => _PodcastChannelDetailScreenState();
}

class _PodcastChannelDetailScreenState extends State<PodcastChannelDetailScreen> {
  late Future<List<PodcastEpisode>> _episodesFuture;

  @override
  void initState() {
    super.initState();
    _episodesFuture = fetchPodcastEpisodes(widget.channel.id);
  }

  Future<List<PodcastEpisode>> fetchPodcastEpisodes(int channelId) async {
    final response = await http.get(Uri.parse('http://10.0.2.2:8000/api/podcast?podcast_id=$channelId'));
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((e) => PodcastEpisode.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load podcast episodes');
    }
  }

  @override
  Widget build(BuildContext context) {
    final channel = widget.channel;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    channel.gambar,
                    fit: BoxFit.cover,
                    errorBuilder: (c, o, s) => Container(
                      color: Colors.grey[300],
                      child: const Icon(Icons.podcasts, color: Colors.grey, size: 80),
                    ),
                  ),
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
                    child: Text(
                      channel.nama,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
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
                  IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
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
            child: FutureBuilder<List<PodcastEpisode>>(
              future: _episodesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snapshot.hasError) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(child: Text('Gagal memuat episode')),
                  );
                }
                final episodes = snapshot.data!;
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: episodes.length,
                  itemBuilder: (context, index) {
                    final episode = episodes[index];
                    return _buildEpisodeItem(episode, onTap: () {
                      // TODO: Navigasi ke halaman player
                    });
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEpisodeItem(PodcastEpisode episode, {VoidCallback? onTap}) {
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
              image: NetworkImage(episode.image),
              fit: BoxFit.cover,
              onError: (e, s) {},
            ),
          ),
        ),
        title: Text(
          episode.judul,
          style: const TextStyle(fontWeight: FontWeight.w600),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              episode.tglPublikasi,
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(height: 4),
            Text(
              episode.pembicara,
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        trailing: IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
      ),
    );
  }
}
