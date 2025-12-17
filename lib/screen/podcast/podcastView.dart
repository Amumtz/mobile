// file: lib/screen/podcast/podcastView.dart
import 'dart:async';
import 'package:flutter/material.dart';
import '../../screen/profile/profile_screen.dart';
import '../../screen/beranda/beranda_screen.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../database/databaseHelper.dart';
import '../../service/shared_preferences_service.dart';
import '../../widgets/bottom_nav_bar.dart';
import 'podcastKategori.dart';
import '../podcast/playlist_screen.dart';
import '../../widgets/bottom_nav_bar.dart';

class MusicPlayerScreen extends StatefulWidget {
  final Map<String, dynamic> episode;

  const MusicPlayerScreen({super.key, required this.episode});

  @override
  _MusicPlayerScreenState createState() => _MusicPlayerScreenState();
}

class _MusicPlayerScreenState extends State<MusicPlayerScreen> {
  late final AudioPlayer _player;

  bool _isInitialized = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  bool _isPlaying = false;
  bool _isFavorited = false;
  bool _isSliderChanging = false;
  final DatabaseHelper _dbHelper = DatabaseHelper();
  int? _userId;
  double _volume = 1.0; // 0.0..1.0

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _loadUserId();
    _loadFavoriteStatus();
    _initAudio();
  }

  Future<void> _loadUserId() async {
    _userId = await SharedPreferencesService.getUserId();
  }

  Future<void> _loadFavoriteStatus() async {
    // Cek apakah podcast ini favorit
    if (widget.episode['id'] != null) {
      final podcast = await _dbHelper.getPodcastById(widget.episode['id']);
      if (podcast != null) {
        setState(() {
          _isFavorited = podcast['is_favorite'] == 1;
        });
      }
    }
  }

  String get _audioUrl {
    final audio = widget.episode['audio_url'] as String? ?? '';

    // Jika menggunakan asset
    if (audio.startsWith('assets/')) {
      return audio;
    }

    // Jika menggunakan URL lokal dummy
    return 'assets/audios/sample_podcast.mp3'; // Ganti dengan file audio Anda
  }

  String get _thumbnail {
    final image = widget.episode['image_url'] as String? ?? '';

    // Jika menggunakan asset
    if (image.startsWith('assets/')) {
      return image;
    }

    // Fallback ke asset default
    return 'assets/images/coverPodcast (1).png';
  }

  String get _title {
    return widget.episode['title'] ?? widget.episode['judul'] ?? '-';
  }

  String get _speaker {
    return widget.episode['speaker'] ?? widget.episode['pembicara'] ?? '';
  }

  Future<void> _initAudio() async {
    try {
      print("Loading audio from: $_audioUrl");

      if (_audioUrl.startsWith('assets/')) {
        // Untuk asset lokal
        final assetPath = _audioUrl.replaceFirst('assets/', '');
        await _player.setSource(AssetSource(assetPath));
      } else {
        // Untuk URL jaringan (timeout untuk mencegah hang)
        await _player.setSourceUrl(_audioUrl).timeout(Duration(seconds: 10));
      }

      print("Audio source set successfully!");

      _player.onDurationChanged.listen((d) {
        if (mounted) setState(() => _duration = d);
      });

      _player.onPositionChanged.listen((p) {
        if (mounted && !_isSliderChanging) setState(() => _position = p);
      });

      _player.onPlayerStateChanged.listen((state) {
        if (mounted) setState(() => _isPlaying = state == PlayerState.playing);
      });

      if (mounted) setState(() => _isInitialized = true);
    } on TimeoutException {
      print("Timeout loading audio");
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Audio tidak dapat dimuat")));
      }
    } catch (e) {
      print("Error initializing audio: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal memuat audio: ${e.toString()}")),
        );
      }
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  void _togglePlayPause() async {
    if (!_isInitialized) {
      print("Audio belum diinisialisasi");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Audio sedang dimuat...")));
      return;
    }

    try {
      if (_isPlaying) {
        await _player.pause();
      } else {
        // Jika di akhir track, mulai dari awal
        if (_position >= _duration && _duration > Duration.zero) {
          await _player.seek(Duration.zero);
        }
        await _player.resume();
      }
    } catch (e) {
      print("Error play/pause: $e");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengontrol pemutaran: ${e.toString()}'),
          ),
        );
      }
    }
  }

  void _seekTo(double value) {
    final newPosition = Duration(seconds: value.round());
    _player.seek(newPosition);
    setState(() {
      _position = newPosition;
      _isSliderChanging = false;
    });
  }

  void _showSongOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          image: DecorationImage(
                            image:
                                _thumbnail.startsWith('http')
                                    ? NetworkImage(_thumbnail) as ImageProvider
                                    : AssetImage(_thumbnail),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: 4),
                            Text(
                              _speaker,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          _isFavorited ? Icons.favorite : Icons.favorite_border,
                          color: _isFavorited ? Colors.red : Colors.grey[600],
                        ),
                        onPressed: () async {
                          if (widget.episode['id'] != null) {
                            await _dbHelper.togglePodcastFavorite(
                              widget.episode['id'],
                              !_isFavorited,
                            );
                            setState(() {
                              _isFavorited = !_isFavorited;
                            });
                            setModalState(() {});

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  _isFavorited
                                      ? 'Ditambahkan ke favorit'
                                      : 'Dihapus dari favorit',
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                  Divider(height: 30),
                  _buildOptionItem(
                    Icons.playlist_add,
                    'Tambahkan ke playlist',
                    onTap: () {
                      Navigator.pop(context);
                      _showPlaylistDialog(context);
                    },
                  ),
                  _buildOptionItem(
                    Icons.download_outlined,
                    'Download',
                    onTap: () {
                      Navigator.pop(context);
                      _downloadPodcast();
                    },
                  ),
                  _buildOptionItem(
                    Icons.person_outline,
                    'Lihat pembicara',
                    onTap: () {
                      Navigator.pop(context);
                      // Navigasi ke halaman pembicara
                    },
                  ),
                  _buildOptionItem(
                    Icons.share,
                    'Bagikan',
                    onTap: () {
                      Navigator.pop(context);
                      _sharePodcast();
                    },
                  ),
                  SizedBox(height: 10),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showPlaylistDialog(BuildContext context) async {
    if (_userId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Silakan login terlebih dahulu')));
      return;
    }

    final playlists = await _dbHelper.getUserPlaylists(_userId!);
    final podcastId = widget.episode['id'];

    if (podcastId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Tidak dapat menambahkan ke playlist')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Pilih Playlist'),
          content: Container(
            width: double.maxFinite,
            height: 300,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: playlists.length + 1,
              itemBuilder: (context, index) {
                if (index == playlists.length) {
                  return ListTile(
                    leading: Icon(Icons.add),
                    title: Text('Buat Playlist Baru'),
                    onTap: () {
                      Navigator.pop(context);
                      _createNewPlaylistDialog(context, podcastId);
                    },
                  );
                }

                final playlist = playlists[index];
                return FutureBuilder<bool>(
                  future: _dbHelper.isPodcastInPlaylist(
                    playlist['id'],
                    podcastId,
                  ),
                  builder: (context, snapshot) {
                    final isInPlaylist = snapshot.data ?? false;
                    return ListTile(
                      leading: Icon(
                        isInPlaylist ? Icons.check_circle : Icons.playlist_play,
                        color: isInPlaylist ? Colors.green : Colors.grey,
                      ),
                      title: Text(playlist['name']),
                      subtitle: Text(playlist['description'] ?? ''),
                      onTap: () async {
                        if (isInPlaylist) {
                          await _dbHelper.removeFromPlaylist(
                            playlistId: playlist['id'],
                            podcastId: podcastId,
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Dihapus dari ${playlist['name']}'),
                            ),
                          );
                        } else {
                          await _dbHelper.addToPlaylist(
                            playlistId: playlist['id'],
                            podcastId: podcastId,
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Ditambahkan ke ${playlist['name']}',
                              ),
                            ),
                          );
                        }
                        Navigator.pop(context);
                      },
                    );
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Batal'),
            ),
          ],
        );
      },
    );
  }

  void _createNewPlaylistDialog(BuildContext context, int podcastId) {
    TextEditingController controller = TextEditingController();
    TextEditingController descController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Buat Playlist Baru'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: controller,
                  decoration: InputDecoration(
                    labelText: 'Nama Playlist',
                    border: OutlineInputBorder(),
                    hintText: 'Misal: Podcast Favorit',
                  ),
                ),
                SizedBox(height: 10),
                TextField(
                  controller: descController,
                  decoration: InputDecoration(
                    labelText: 'Deskripsi (opsional)',
                    border: OutlineInputBorder(),
                    hintText: 'Misal: Kumpulan podcast yang sering didengarkan',
                  ),
                  maxLines: 3,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (controller.text.isNotEmpty && _userId != null) {
                  final playlistId = await _dbHelper.createPlaylist(
                    userId: _userId!,
                    name: controller.text,
                    description: descController.text,
                  );
                  await _dbHelper.addToPlaylist(
                    playlistId: playlistId,
                    podcastId: podcastId,
                  );
                  Navigator.pop(context); // Tutup dialog buat playlist
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Playlist "${controller.text}" dibuat dan podcast ditambahkan',
                      ),
                    ),
                  );
                }
              },
              child: Text('Buat'),
            ),
          ],
        );
      },
    );
  }

  void _downloadPodcast() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Fitur download akan segera hadir')));
  }

  void _sharePodcast() {
    final shareText = 'Dengarkan "$_title" oleh $_speaker di Harmonease App';
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Berbagi: $shareText')));
  }

  void _showVolumeControl() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Volume',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.volume_off),
                  Expanded(
                    child: Slider(
                      value: _volume,
                      min: 0.0,
                      max: 1.0,
                      divisions: 20,
                      onChanged: (value) {
                        setState(() {
                          _volume = value;
                        });
                        _player.setVolume(_volume);
                      },
                    ),
                  ),
                  const Icon(Icons.volume_up),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOptionItem(IconData icon, String text, {VoidCallback? onTap}) {
    return ListTile(
      leading: Icon(icon, color: Colors.black87),
      title: Text(text),
      onTap: onTap,
    );
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '${d.inHours > 0 ? '${d.inHours}:' : ''}$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    double maxSlider =
        _duration.inSeconds > 0 ? _duration.inSeconds.toDouble() : 1;
    double valueSlider = _position.inSeconds.toDouble().clamp(0.0, maxSlider);

    final imageProvider =
        _thumbnail.startsWith('http')
            ? NetworkImage(_thumbnail) as ImageProvider<Object>
            : AssetImage(_thumbnail) as ImageProvider<Object>;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text('Sedang Diputar', style: TextStyle(color: Colors.black)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.queue_music, color: Colors.black),
            tooltip: 'Playlist',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PlaylistScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.black),
            onPressed: () => _showSongOptions(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 30),
            Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
                image: DecorationImage(image: imageProvider, fit: BoxFit.cover),
              ),
            ),
            SizedBox(height: 40),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                children: [
                  Text(
                    _title,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      height: 1.3,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 12),
                  Text(
                    _speaker.isNotEmpty
                        ? _speaker
                        : 'Tidak ada informasi pembicara',
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 8),
                  if (widget.episode['publish_date'] != null)
                    Text(
                      'Dipublikasikan: ${widget.episode['publish_date']}',
                      style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                    ),
                ],
              ),
            ),
            SizedBox(height: 30),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                children: [
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: Color(0xFF7AD8FE),
                      inactiveTrackColor: Colors.grey[300],
                      thumbColor: Color(0xFF7AD8FE),
                      thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6),
                      overlayShape: RoundSliderOverlayShape(overlayRadius: 12),
                      trackHeight: 4,
                    ),
                    child: Slider(
                      value: valueSlider,
                      min: 0,
                      max: maxSlider,
                      onChanged: (double value) {
                        setState(() {
                          _isSliderChanging = true;
                          _position = Duration(seconds: value.round());
                        });
                      },
                      onChangeEnd: (double value) {
                        _seekTo(value);
                      },
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _formatDuration(_position),
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          _formatDuration(_duration),
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 40),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.volume_up, size: 28),
                    color: Colors.grey[600],
                    onPressed: _showVolumeControl,
                    tooltip: 'Atur Volume',
                  ),
                  IconButton(
                    icon: const Icon(Icons.shuffle, size: 28),
                    color: Colors.grey[600],
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Mode acak')),
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.skip_previous, size: 32),
                    color: Colors.black,
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Episode sebelumnya')),
                      );
                    },
                  ),
                  GestureDetector(
                    onTap: _isInitialized ? _togglePlayPause : null,
                    child: Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        color: const Color(0xFF7AD8FE),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF7AD8FE).withOpacity(0.5),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Icon(
                        _isPlaying ? Icons.pause : Icons.play_arrow,
                        size: 36,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.skip_next, size: 32),
                    color: Colors.black,
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Episode selanjutnya')),
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.repeat, size: 28),
                    color: Colors.grey[600],
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Mode ulang')),
                      );
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: 40),
            if (widget.episode['description'] != null)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Deskripsi',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      widget.episode['description']!,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey[700],
                        height: 1.5,
                      ),
                      textAlign: TextAlign.justify,
                    ),
                  ],
                ),
              ),
            SizedBox(height: 30),
          ],
        ),
      ),

      bottomNavigationBar: const BottomNavBar(currentIndex: 1),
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
}
