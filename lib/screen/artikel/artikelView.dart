import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:harmonease/models/artikel.dart' as artikel_model;
import 'package:harmonease/models/comment.dart'; // Add this import
import 'package:http/http.dart' as http;
import '../../services/api_service.dart';
import '../podcast/podcastKategori.dart';
import 'package:harmonease/screen/beranda/beranda_screen.dart';
import 'package:harmonease/screen/profile/profile_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class ArtikelView extends StatefulWidget {
  final int artikelId;
  const ArtikelView({Key? key, required this.artikelId}) : super(key: key);

  @override
  State<ArtikelView> createState() => _ArtikelViewState();
}

class _ArtikelViewState extends State<ArtikelView> {
  late Future<artikel_model.Artikel> artikelFuture;
  List<Comment> comments = [];
  bool loadingComments = false;
  bool sendingComment = false;
  String? commentError;
  final TextEditingController _commentController = TextEditingController();
  int? editingCommentId;

  int? _currentUserId;

  final commentInputKey =
      GlobalKey(); // Add this at the top of your _ArtikelViewState class

  @override
  void initState() {
    super.initState();

    // Force current user ID to 8
    SharedPreferences.getInstance().then((prefs) {
      prefs.setInt('user_id', 8);
      setState(() {
        _currentUserId = 8;
      });
    });

    // Initialize article and comments
    _initializeData();
  }

  Future<void> _initializeData() async {
    try {
      // Load user ID first
      await loadCurrentUserId();
      print('Current user ID: $_currentUserId');

      // Then load article
      artikelFuture = ApiService.fetchArtikelById(widget.artikelId);
      final artikel = await artikelFuture;
      print('Article loaded with ID: ${artikel.id}');

      // Finally load comments
      await fetchComments(artikelId: widget.artikelId);
    } catch (e) {
      print('Error initializing data: $e');
      setState(() {
        commentError = 'Error loading data: $e';
      });
    }
  }

  Future<void> loadCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentUserId = prefs.getInt('user_id');
    });
  }

  // Update the fetchComments function
  Future<void> fetchComments({required int artikelId}) async {
    setState(() {
      loadingComments = true;
      commentError = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      print('Fetching comments for article: $artikelId');
      print('Using token: $token');

      // Updated URL to match Laravel route
      final url = Uri.parse(
        'http://10.0.2.2:8000/api/artikel/$artikelId/comments',
      );
      print('Request URL: $url');

      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        if (responseData.containsKey('data')) {
          final List<dynamic> commentsData = responseData['data'];
          setState(() {
            comments =
                commentsData
                    .map(
                      (data) => Comment.fromJson(data as Map<String, dynamic>),
                    )
                    .toList();
            loadingComments = false;
          });
          print('Loaded ${comments.length} comments');
        } else {
          throw Exception('Invalid response format: missing data field');
        }
      } else {
        throw Exception('Failed to load comments: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching comments: $e');
      setState(() {
        commentError = 'Error: $e';
        loadingComments = false;
      });
    }

    // Add debug prints after loading comments
    print('Debug - Comment ownership:');
    print('Current user ID: $_currentUserId');
    for (var comment in comments) {
      print('Comment ID: ${comment.id}, User ID: ${comment.userId}');
    }
  }

  // Update addComment function to match Laravel route
  Future<void> addComment({
    required int artikelId,
    required String content,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    setState(() {
      sendingComment = true;
      commentError = null;
    });

    try {
      final response = await http.post(
        Uri.parse('http://10.0.2.2:8000/api/artikel/$artikelId/comments'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({'content': content}),
      );

      print('ADD COMMENT STATUS: ${response.statusCode}');
      print('ADD COMMENT BODY: ${response.body}');

      if (response.statusCode == 201) {
        _commentController.clear();
        await fetchComments(artikelId: artikelId);
      } else {
        setState(() {
          commentError = 'Gagal menambah komentar: ${response.statusCode}';
        });
      }
    } catch (e) {
      print('Error adding comment: $e');
      setState(() {
        commentError = 'Error: $e';
      });
    } finally {
      setState(() {
        sendingComment = false;
      });
    }
  }

  // Update updateComment function to use PUT method
  Future<void> updateComment({
    required int commentId,
    required String content,
    required int artikelId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    setState(() {
      sendingComment = true;
      commentError = null;
    });

    try {
      final response = await http.put(
        Uri.parse('http://10.0.2.2:8000/api/comments/$commentId'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({'content': content}),
      );

      print('UPDATE COMMENT STATUS: ${response.statusCode}');
      print('UPDATE COMMENT BODY: ${response.body}');

      if (response.statusCode == 200) {
        _commentController.clear();
        editingCommentId = null;
        await fetchComments(artikelId: artikelId);
      } else {
        setState(() {
          commentError = 'Gagal mengupdate komentar: ${response.statusCode}';
        });
      }
    } catch (e) {
      print('Error updating comment: $e');
      setState(() {
        commentError = 'Error: $e';
      });
    } finally {
      setState(() {
        sendingComment = false;
      });
    }
  }

  // Update deleteComment function to include auth token
  Future<void> deleteComment({
    required int commentId,
    required int artikelId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    setState(() {
      commentError = null;
    });

    try {
      final response = await http.delete(
        Uri.parse('http://10.0.2.2:8000/api/comments/$commentId'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('DELETE COMMENT STATUS: ${response.statusCode}');
      print('DELETE COMMENT BODY: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        await fetchComments(artikelId: artikelId);
      } else {
        setState(() {
          commentError = 'Gagal menghapus komentar: ${response.statusCode}';
        });
      }
    } catch (e) {
      print('Error deleting comment: $e');
      setState(() {
        commentError = 'Error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Artikel',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      bottomNavigationBar: _buildBottomNavigationBar(context),
      body: SafeArea(
        child: FutureBuilder<artikel_model.Artikel>(
          future: artikelFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(
                child: Text('Gagal memuat artikel: ${snapshot.error}'),
              );
            } else if (!snapshot.hasData) {
              return const Center(child: Text('Artikel tidak ditemukan'));
            }
            final artikel = snapshot.data!;
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      artikel.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child:
                          (artikel.images.isNotEmpty &&
                                  artikel.images[0].path.isNotEmpty)
                              ? Image.network(
                                'http://10.0.2.2:8000/' +
                                    artikel.images[0].path,
                                height: 180,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder:
                                    (context, error, stackTrace) => Image.asset(
                                      'assets/images/artikel (3).png',
                                      height: 180,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                              )
                              : Image.asset(
                                'assets/images/artikel (3).png',
                                height: 180,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                    ),
                    const SizedBox(height: 12),
                    Text(artikel.content, style: const TextStyle(fontSize: 14)),
                    const SizedBox(height: 16),
                    const Text(
                      'Komentar:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    loadingComments
                        ? const Center(child: CircularProgressIndicator())
                        : commentError != null
                        ? Text(commentError!)
                        : comments.isEmpty
                        ? const Text('Belum ada komentar')
                        : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: comments.length,
                          itemBuilder: (context, idx) {
                            final comment = comments[idx];
                            return Card(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Comment content and user info
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            comment.user?.name ?? 'Anonymous',
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            comment.content,
                                            style: const TextStyle(
                                              fontSize: 14,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          if (comment.createdAt != null)
                                            Text(
                                              DateFormat(
                                                'dd MMM yyyy, HH:mm',
                                              ).format(comment.createdAt!),
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    // Edit and Delete buttons
                                    if (_currentUserId == comment.userId)
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            icon: const Icon(
                                              Icons.edit,
                                              color: Colors.blue,
                                              size: 20,
                                            ),
                                            onPressed: () {
                                              setState(() {
                                                editingCommentId = comment.id;
                                                _commentController.text =
                                                    comment.content;
                                              });
                                              // Scroll to comment input
                                              final context =
                                                  commentInputKey
                                                      .currentContext;
                                              if (context != null) {
                                                Scrollable.ensureVisible(
                                                  context,
                                                  duration: const Duration(
                                                    milliseconds: 300,
                                                  ),
                                                );
                                              }
                                            },
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.delete,
                                              color: Colors.red,
                                              size: 20,
                                            ),
                                            onPressed:
                                                () => showDialog(
                                                  context: context,
                                                  builder:
                                                      (context) => AlertDialog(
                                                        title: const Text(
                                                          'Hapus Komentar',
                                                        ),
                                                        content: const Text(
                                                          'Anda yakin ingin menghapus komentar ini?',
                                                        ),
                                                        actions: [
                                                          TextButton(
                                                            onPressed:
                                                                () =>
                                                                    Navigator.pop(
                                                                      context,
                                                                    ),
                                                            child: const Text(
                                                              'Batal',
                                                            ),
                                                          ),
                                                          TextButton(
                                                            onPressed: () {
                                                              Navigator.pop(
                                                                context,
                                                              );
                                                              deleteComment(
                                                                commentId:
                                                                    comment.id,
                                                                artikelId:
                                                                    widget
                                                                        .artikelId,
                                                              );
                                                            },
                                                            child: const Text(
                                                              'Hapus',
                                                              style: TextStyle(
                                                                color:
                                                                    Colors.red,
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                ),
                                          ),
                                        ],
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                    const SizedBox(height: 8),
                    Container(
                      key: commentInputKey, // Add this line
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12.0,
                        vertical: 8.0,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: TextField(
                        controller: _commentController,
                        maxLines: 4,
                        decoration: InputDecoration(
                          hintText:
                              editingCommentId == null
                                  ? 'Tulis komentar Anda di sini...'
                                  : 'Edit komentar Anda...',
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        ElevatedButton(
                          onPressed:
                              sendingComment
                                  ? null
                                  : () {
                                    if (_commentController.text.trim().isEmpty)
                                      return;
                                    if (editingCommentId == null) {
                                      addComment(
                                        artikelId: widget.artikelId,
                                        content: _commentController.text.trim(),
                                      );
                                    } else {
                                      updateComment(
                                        commentId: editingCommentId!,
                                        content: _commentController.text.trim(),
                                        artikelId: widget.artikelId,
                                      );
                                    }
                                  },
                          child: Text(
                            editingCommentId == null
                                ? 'Tambah Komentar'
                                : 'Update Komentar',
                          ),
                        ),
                        if (editingCommentId != null)
                          TextButton(
                            onPressed: () {
                              setState(() {
                                editingCommentId = null;
                                _commentController.clear();
                              });
                            },
                            child: const Text('Batal'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            );
          },
        ),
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

  Future<int> getCurrentUserId() {
    final prefs = SharedPreferences.getInstance();
    return prefs.then((prefs) => prefs.getInt('user_id') ?? 0);
  }
}