// file: lib/screen/video/videoView.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../database/databaseHelper.dart';
import '../../service/shared_preferences_service.dart';
import '../../service/videoService.dart';

class VideoPlayerScreen extends StatefulWidget {
  final Map<String, dynamic> video;

  const VideoPlayerScreen({super.key, required this.video});

  @override
  _VideoPlayerScreenState createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  VideoPlayerController? _controller;
  late Future<void> _initializeVideoPlayerFuture;
  bool _isPlaying = false;
  bool _isFavorite = false;
  bool _isLiked = false;
  bool _isDisliked = false;
  int _likeCount = 0;
  int _dislikeCount = 0;
  int _viewCount = 0;
  
  final VideoService _videoService = VideoService();
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final TextEditingController _commentController = TextEditingController();
  List<Map<String, dynamic>> _comments = [];
  bool _isLoadingComments = false;
  int? _userId;
  
  bool _hasError = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _initializeVideoPlayerFuture = _initController();
    _loadFavoriteStatus();
    _loadLikeStatus();
    _loadUserId();
    _loadComments();
    
    // Initialize counts
    _viewCount = widget.video['views'] ?? 0;
    _likeCount = widget.video['likes'] ?? 0;
    _dislikeCount = widget.video['dislikes'] ?? 0;
  }

  Future<void> _loadUserId() async {
    _userId = await SharedPreferencesService.getUserId();
  }

  Future<void> _loadFavoriteStatus() async {
    final video = await _videoService.getVideoById(widget.video['id']);
    if (video != null && mounted) {
      setState(() {
        _isFavorite = (video['is_favorite'] == 1);
      });
    }
  }

  Future<void> _loadLikeStatus() async {
    // This is a dummy implementation
    // In real app, you would fetch from database
    setState(() {
      _isLiked = false;
      _isDisliked = false;
    });
  }

  Future<void> _loadComments() async {
    setState(() {
      _isLoadingComments = true;
    });
    
    // Dummy comments for now
    // In real app, fetch from database
    await Future.delayed(Duration(milliseconds: 500));
    
    setState(() {
      _comments = [
        {
          'id': 1,
          'user_name': 'Andi Pratama',
          'user_avatar': 'assets/images/avatar1.png',
          'comment': 'Video yang sangat informatif!',
          'time_ago': '2 jam yang lalu',
          'likes': 12,
        },
        {
          'id': 2,
          'user_name': 'Sari Wijaya',
          'user_avatar': 'assets/images/avatar2.png',
          'comment': 'Sangat membantu untuk relaksasi',
          'time_ago': '1 hari yang lalu',
          'likes': 8,
        },
        {
          'id': 3,
          'user_name': 'Budi Santoso',
          'user_avatar': 'assets/images/avatar3.png',
          'comment': 'Tekniknya mudah dipraktikkan',
          'time_ago': '3 hari yang lalu',
          'likes': 5,
        },
      ];
      _isLoadingComments = false;
    });
  }

  Future<void> _initController() async {
    final rawPath =
        (widget.video['video_url'] ?? widget.video['video_path'] ?? '')
            .toString()
            .trim();

    // For collecting attempted candidates (for clearer error message)
    final List<String> attempted = <String>[];

    // Network source
    if (rawPath.isNotEmpty &&
        (rawPath.startsWith('http://') || rawPath.startsWith('https://'))) {
      attempted.add(rawPath);
      try {
        _controller = VideoPlayerController.network(rawPath);
        await _controller!.initialize();
        _startPlayback();
        await _videoService.incrementViews(widget.video['id']);
        _hasError = false;
        return;
      } catch (e) {
        _hasError = true;
        _errorMessage = 'Gagal memuat video dari jaringan: $e';
        return;
      }
    }

    // Build candidate asset paths without duplicating 'assets/' prefix
    final Set<String> candidates = <String>{};

    if (rawPath.isEmpty) {
      candidates.add('assets/videos/video.mp4');
    } else {
      // If rawPath already contains 'assets/' or 'videos/' keep it as-is
      if (rawPath.startsWith('assets/') || rawPath.startsWith('videos/')) {
        candidates.add(rawPath);
      } else {
        // rawPath might be 'videos/name.mp4' or 'name.mp4' or a path with folders
        candidates.add(rawPath); // try raw first
        candidates.add('assets/$rawPath');
        candidates.add('assets/videos/$rawPath');
        candidates.add('videos/$rawPath');
      }

      // Also try the filename-only forms
      final segments = rawPath.split('/');
      final filename = segments.isNotEmpty ? segments.last : rawPath;
      if (filename.isNotEmpty) {
        candidates.add('assets/videos/$filename');
        candidates.add('videos/$filename');
      }

      // Always add a fallback sample (only if not already in set)
      candidates.add('assets/videos/video.mp4');
    }

    // Try each unique candidate until one initializes
    Exception? lastEx;
    for (final candidate in candidates) {
      // avoid duplicate attempts
      if (attempted.contains(candidate)) continue;
      attempted.add(candidate);

      try {
        // dispose previous controller if any
        await _controller?.dispose().catchError((_) {});
        _controller = VideoPlayerController.asset(candidate);
        await _controller!.initialize();
        _startPlayback();
        await _videoService.incrementViews(widget.video['id']);
        _hasError = false;
        _errorMessage = '';
        return;
      } catch (e) {
        lastEx = e is Exception ? e : Exception(e.toString());
        // continue trying next candidate
      }
    }

    // all candidates failed
    _controller = null;
    _hasError = true;
    _errorMessage =
        'Tidak dapat memuat video dari semua kemungkinan path.\nDicoba: ${attempted.join(', ')}\nError terakhir: ${lastEx?.toString() ?? 'unknown'}';
  }

  void _startPlayback() {
    if (_controller != null) {
      try {
        _controller!.play();
        setState(() {
          _isPlaying = true;
        });
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    try {
      _controller?.dispose();
    } catch (_) {}
    _commentController.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    if (_controller == null) return;
    setState(() {
      if (_isPlaying) {
        _controller!.pause();
      } else {
        _controller!.play();
      }
      _isPlaying = !_isPlaying;
    });
  }

  void _toggleFavorite() async {
    await _videoService.toggleFavorite(widget.video['id'], !_isFavorite);
    if (!mounted) return;
    setState(() {
      _isFavorite = !_isFavorite;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isFavorite ? 'Ditambahkan ke favorit' : 'Dihapus dari favorit',
        ),
      ),
    );
  }

  void _toggleLike() {
    setState(() {
      if (_isLiked) {
        _isLiked = false;
        _likeCount--;
      } else {
        _isLiked = true;
        _likeCount++;
        if (_isDisliked) {
          _isDisliked = false;
          _dislikeCount--;
        }
      }
    });
  }

  void _toggleDislike() {
    setState(() {
      if (_isDisliked) {
        _isDisliked = false;
        _dislikeCount--;
      } else {
        _isDisliked = true;
        _dislikeCount++;
        if (_isLiked) {
          _isLiked = false;
          _likeCount--;
        }
      }
    });
  }

  void _shareVideo() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Bagikan Video',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildShareOption(Icons.message, 'WhatsApp'),
                  _buildShareOption(Icons.facebook, 'Facebook'),
                  _buildShareOption(Icons.share, 'Lainnya'),
                  _buildShareOption(Icons.link, 'Salin Link'),
                ],
              ),
              SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildShareOption(IconData icon, String label) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Color(0xFF7AD8FE).withOpacity(0.1),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Icon(icon, size: 30, color: Color(0xFF7AD8FE)),
        ),
        SizedBox(height: 8),
        Text(label, style: TextStyle(fontSize: 12)),
      ],
    );
  }

  void _addToPlaylist() {
    if (_userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Silakan login terlebih dahulu'))
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Tambahkan ke Playlist'),
          content: Container(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: Icon(Icons.add),
                  title: Text('Buat Playlist Baru'),
                  onTap: () {
                    Navigator.pop(context);
                    _createNewPlaylist();
                  },
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.playlist_play),
                  title: Text('Relaksasi Favorit'),
                  onTap: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Ditambahkan ke playlist'))
                    );
                  },
                ),
                ListTile(
                  leading: Icon(Icons.playlist_play),
                  title: Text('Meditasi Pagi'),
                  onTap: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Ditambahkan ke playlist'))
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _createNewPlaylist() {
    showDialog(
      context: context,
      builder: (context) {
        TextEditingController controller = TextEditingController();
        return AlertDialog(
          title: Text('Buat Playlist Baru'),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: 'Nama playlist',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.isNotEmpty) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Playlist "${controller.text}" dibuat'))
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

  void _addComment() {
    if (_commentController.text.trim().isEmpty) return;
    
    final newComment = {
      'id': _comments.length + 1,
      'user_name': 'Anda',
      'user_avatar': 'assets/images/avatar_default.png',
      'comment': _commentController.text,
      'time_ago': 'Baru saja',
      'likes': 0,
    };
    
    setState(() {
      _comments.insert(0, newComment);
      _commentController.clear();
    });
    
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.video['title'] ?? widget.video['judul'] ?? '';
    final description =
        widget.video['description'] ?? widget.video['deskripsi'] ?? '';
    final uploadDate = widget.video['upload_date'] ?? '';
    final channelName = widget.video['channel'] ?? widget.video['speaker'] ?? 'Harmonease Channel';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Video',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.cast, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Video Player Section
          _buildVideoPlayer(),
          
          // Video Info Section
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title and Channel Info
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            height: 1.4,
                          ),
                        ),
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Text(
                              '$_viewCount ditonton • $uploadDate',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  // Action Buttons Row
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Like Button
                        _buildActionButton(
                          icon: _isLiked ? Icons.thumb_up : Icons.thumb_up_alt_outlined,
                          label: '$_likeCount',
                          color: _isLiked ? Color(0xFF7AD8FE) : Colors.grey[600]!,
                          onPressed: _toggleLike,
                        ),
                        
                        // Dislike Button
                        _buildActionButton(
                          icon: _isDisliked ? Icons.thumb_down : Icons.thumb_down_alt_outlined,
                          label: '$_dislikeCount',
                          color: _isDisliked ? Colors.red : Colors.grey[600]!,
                          onPressed: _toggleDislike,
                        ),
                        
                        // Share Button
                        _buildActionButton(
                          icon: Icons.share,
                          label: 'Bagikan',
                          color: Colors.grey[600]!,
                          onPressed: _shareVideo,
                        ),
                        
                        // Playlist Button
                        _buildActionButton(
                          icon: Icons.playlist_add,
                          label: 'Playlist',
                          color: Colors.grey[600]!,
                          onPressed: _addToPlaylist,
                        ),
                        
                        // Favorite Button
                        _buildActionButton(
                          icon: _isFavorite ? Icons.favorite : Icons.favorite_border,
                          label: 'Favorit',
                          color: _isFavorite ? Colors.red : Colors.grey[600]!,
                          onPressed: _toggleFavorite,
                        ),
                      ],
                    ),
                  ),
                  
                  Divider(height: 1),
                  
                  // Channel Info
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: Color(0xFF7AD8FE).withOpacity(0.2),
                          child: Icon(
                            Icons.person,
                            color: Color(0xFF7AD8FE),
                            size: 28,
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                channelName,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                '1.2M subscribers',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Color(0xFF7AD8FE),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Subscribe',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Description
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Deskripsi',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          description,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[700],
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  SizedBox(height: 20),
                  
                  // Comments Section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Komentar',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${_comments.length} komentar',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        
                        // Add Comment Input
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: Colors.grey[200],
                              child: Icon(
                                Icons.person,
                                color: Colors.grey[600],
                                size: 22,
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 16),
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(25),
                                ),
                                child: TextField(
                                  controller: _commentController,
                                  decoration: InputDecoration(
                                    hintText: 'Tambahkan komentar...',
                                    border: InputBorder.none,
                                    suffixIcon: IconButton(
                                      icon: Icon(Icons.send, color: Color(0xFF7AD8FE)),
                                      onPressed: _addComment,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        
                        SizedBox(height: 20),
                        
                        // Comments List
                        _isLoadingComments
                            ? Center(child: CircularProgressIndicator())
                            : _comments.isEmpty
                                ? Center(
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.chat_bubble_outline,
                                          size: 60,
                                          color: Colors.grey[300],
                                        ),
                                        SizedBox(height: 12),
                                        Text(
                                          'Belum ada komentar',
                                          style: TextStyle(color: Colors.grey[600]),
                                        ),
                                        SizedBox(height: 8),
                                        Text(
                                          'Jadilah yang pertama berkomentar!',
                                          style: TextStyle(color: Colors.grey[500], fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  )
                                : ListView.builder(
                                    shrinkWrap: true,
                                    physics: NeverScrollableScrollPhysics(),
                                    itemCount: _comments.length,
                                    itemBuilder: (context, index) {
                                      final comment = _comments[index];
                                      return _buildCommentItem(comment);
                                    },
                                  ),
                      ],
                    ),
                  ),
                  
                  SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoPlayer() {
    return Container(
      color: Colors.black,
      height: 250,
      child: FutureBuilder<void>(
        future: _initializeVideoPlayerFuture,
        builder: (context, snapshot) {
          if (_hasError) {
            return Container(
              color: Colors.black,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.videocam_off,
                      size: 60,
                      color: Colors.white70,
                    ),
                    SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        _errorMessage,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                    SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _initController,
                      icon: Icon(Icons.refresh),
                      label: Text('Coba Lagi'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Container(
              color: Colors.black,
              child: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            );
          }
          if (_controller == null || !_controller!.value.isInitialized) {
            return Container(
              color: Colors.black,
              child: Center(
                child: Text(
                  'Video belum tersedia',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            );
          }
          return Stack(
            alignment: Alignment.center,
            children: [
              AspectRatio(
                aspectRatio: _controller!.value.aspectRatio,
                child: VideoPlayer(_controller!),
              ),
              Positioned.fill(
                child: GestureDetector(
                  onTap: _togglePlayPause,
                  child: Container(
                    color: Colors.transparent,
                    child: Center(
                      child: AnimatedOpacity(
                        opacity: _isPlaying ? 0.0 : 1.0,
                        duration: const Duration(milliseconds: 300),
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.7),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _isPlaying ? Icons.pause : Icons.play_arrow,
                            color: Colors.white,
                            size: 40,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: VideoProgressIndicator(
                  _controller!,
                  allowScrubbing: true,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    widget.video['duration'] ?? '00:00',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Column(
      children: [
        IconButton(
          icon: Icon(icon),
          color: color,
          iconSize: 28,
          onPressed: onPressed,
        ),
        SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildCommentItem(Map<String, dynamic> comment) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.grey[200],
            child: Icon(
              Icons.person,
              color: Colors.grey[600],
              size: 22,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      comment['user_name'],
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      comment['time_ago'],
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4),
                Text(
                  comment['comment'],
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[800],
                  ),
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.thumb_up_alt_outlined, size: 18),
                      color: Colors.grey[500],
                      onPressed: () {},
                    ),
                    Text(
                      '${comment['likes']}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                    SizedBox(width: 16),
                    Text(
                      'Balas',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}