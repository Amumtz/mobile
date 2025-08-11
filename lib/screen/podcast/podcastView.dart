import 'dart:async';
import 'package:flutter/material.dart';
import 'package:harmonease/screen/profile/profile_screen.dart';
import 'package:harmonease/screen/beranda/beranda_screen.dart';
import 'package:audioplayers/audioplayers.dart';

import 'podcastKategori.dart';

class MusicPlayerScreen extends StatefulWidget {
  final dynamic episode;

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

  static const String BASE_URL = "http://10.0.2.2:8000";

  String get _audioUrl {
    final audio = widget.episode['audio'] as String? ?? '';
    return audio.startsWith('http') ? audio : '$BASE_URL/audio/$audio';
  }

  String get _thumbnail {
    final image = widget.episode['image'] as String? ?? '';
    return image.startsWith('http') ? image : '$BASE_URL/image/$image';
  }

  String get _title {
    if (widget.episode is Map && widget.episode['judul'] != null) {
      return widget.episode['judul'];
    }
    return '-';
  }

  String get _durationText {
    if (widget.episode is Map && widget.episode['pembicara'] != null) {
      return widget.episode['pembicara'];
    }
    return '';
  }

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _initAudio();
  }

  Future<void> _initAudio() async {
    try {
      print("Loading audio from: $_audioUrl");
      print("Audio URL: $_audioUrl");
      await _player.setSourceUrl(_audioUrl).timeout(Duration(seconds: 10));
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Server tidak merespon"))
        );
      }
    } catch (e) {
      print("Error initializing audio: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal memuat audio"))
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Audio sedang dimuat..."))
      );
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
          SnackBar(content: Text('Gagal mengontrol pemutaran'))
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
                          image: DecorationImage(
                            image: _thumbnail.startsWith('http')
                                ? NetworkImage(_thumbnail)
                                : AssetImage(_thumbnail) as ImageProvider,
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
                            ),
                            SizedBox(height: 4),
                            Text(
                              _durationText,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          _isFavorited ? Icons.favorite : Icons.favorite_border,
                          color: _isFavorited ? Colors.red : Colors.grey[600],
                        ),
                        onPressed: () {
                          setState(() {
                            _isFavorited = !_isFavorited;
                          });
                          setModalState(() {});
                        },
                      ),
                    ],
                  ),
                  Divider(height: 30),
                  _buildOptionItem(Icons.playlist_add, 'Tambahkan ke playlist'),
                  _buildOptionItem(Icons.download_outlined, 'Download'),
                  _buildOptionItem(Icons.person_outline, 'Buka artis'),
                  _buildOptionItem(Icons.share, 'Bagikan'),
                  _buildOptionItem(Icons.report, 'Laporkan'),
                  SizedBox(height: 10),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildOptionItem(IconData icon, String text) {
    return ListTile(
      leading: Icon(icon, color: Colors.black87),
      title: Text(text),
      onTap: () {},
    );
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '${d.inHours > 0 ? '${d.inHours}:' : ''}$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    double maxSlider = _duration.inSeconds > 0 ? _duration.inSeconds.toDouble() : 1;
double valueSlider = _position.inSeconds.toDouble().clamp(0.0, maxSlider);

    final imageProvider = _thumbnail.startsWith('http')
        ? NetworkImage(_thumbnail)
        : AssetImage(_thumbnail) as ImageProvider;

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
        title: Text('Now Playing', style: TextStyle(color: Colors.black)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.more_vert, color: Colors.black),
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
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.justify,
                  ),
                  SizedBox(height: 8),
                  Text(
                    _durationText.isNotEmpty
                        ? _durationText
                        : 'Tidak ada informasi pembicara',
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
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
                          style: TextStyle(color: Colors.grey),
                        ),
                        Text(
                          _formatDuration(_duration),
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 30),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(Icons.shuffle, size: 28),
                    color: Colors.grey[600],
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: Icon(Icons.skip_previous, size: 32),
                    color: Colors.black,
                    onPressed: () {},
                  ),
                  GestureDetector(
                    onTap: _isInitialized ? _togglePlayPause : null,

                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Color(0xFF7AD8FE),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xFF7AD8FE).withOpacity(0.5),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Icon(
                        _isPlaying ? Icons.pause : Icons.play_arrow,
                        size: 32,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.skip_next, size: 32),
                    color: Colors.black,
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: Icon(Icons.repeat, size: 28),
                    color: Colors.grey[600],
                    onPressed: () {},
                  ),
                ],
              ),
            ),
            SizedBox(height: 40),
            SizedBox(height: 20),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(context),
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
            isActive: true,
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

  // Debugging function (optional)
  // void _printDebugInfo() async {
  //   print('''
  // ===== DEBUG INFO =====
  // Audio URL: $_audioUrl
  // Thumbnail URL: $_thumbnail
  // Server reachable: ${await _checkServerReachability()}
  // Player state: ${_player.state}
  // Duration: $_duration
  // Position: $_position
  // ======================
  // ''');
  // }

  // Future<bool> _checkServerReachability() async {
  //   try {
  //     final response = await http.head(Uri.parse(BASE_URL));
  //     return response.statusCode == 200;
  //   } catch (e) {
  //     return false;
  //   }
  // }
}