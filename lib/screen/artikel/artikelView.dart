// file: lib/screen/artikel/artikelView.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../service/artikelService.dart';
import '../../service/shared_preferences_service.dart';
import '../../model/artikel.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../beranda/beranda_screen.dart';
import '../profile/profile_screen.dart';

class ArtikelView extends StatefulWidget {
  final int artikelId;

  const ArtikelView({Key? key, required this.artikelId}) : super(key: key);

  @override
  State<ArtikelView> createState() => _ArtikelViewState();
}

class _ArtikelViewState extends State<ArtikelView> {
  late Future<Artikel?> artikelFuture; // Ubah menjadi non-null Future
  List<ArticleComment> comments = [];
  bool loadingComments = false;
  bool sendingComment = false;
  String? commentError;
  final TextEditingController _commentController = TextEditingController();
  int? editingCommentId;
  int? _currentUserId;
  String? _currentUserName;

  @override
  void initState() {
    super.initState();

    // CHANGED: inisialisasi artikelFuture segera sehingga FutureBuilder tidak menerima null
    artikelFuture = LocalArtikelService.getArticleById(widget.artikelId);

    // lalu muat user & komentar
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      // Load current user
      await _loadCurrentUser();

      // CHANGED: jangan atur ulang artikelFuture di sini, sudah diinisialisasi di atas

      // Load comments
      await _loadComments();
    } catch (e) {
      print('Error loading data: $e');
      setState(() {
        commentError = 'Error loading data: $e';
      });
    }
  }

  Future<void> _loadCurrentUser() async {
    final userId = await SharedPreferencesService.getUserId();
    final userName = await SharedPreferencesService.getName();

    setState(() {
      _currentUserId = userId;
      _currentUserName = userName;
    });
  }

  Future<void> _loadComments() async {
    setState(() {
      loadingComments = true;
      commentError = null;
    });

    try {
      final article = await LocalArtikelService.getArticleById(
        widget.artikelId,
      );
      if (article != null) {
        // gunakan komentar dari DB (jika ingin sinkron dengan DB, LocalArtikelService.getArticleComments dipakai)
        final commentsFromDb = await LocalArtikelService.getArticleComments(
          widget.artikelId,
        );
        setState(() {
          comments = commentsFromDb;
          loadingComments = false;
        });
      } else {
        setState(() {
          commentError = 'Artikel tidak ditemukan';
          loadingComments = false;
        });
      }
    } catch (e) {
      setState(() {
        commentError = 'Error: $e';
        loadingComments = false;
      });
    }
  }

  Future<void> _addComment() async {
    if (_commentController.text.trim().isEmpty) return;
    if (_currentUserId == null) {
      _showError('Silakan login untuk menambahkan komentar');
      return;
    }

    setState(() {
      sendingComment = true;
      commentError = null;
    });

    try {
      final result = await LocalArtikelService.addComment(
        articleId: widget.artikelId,
        userId: _currentUserId!,
        content: _commentController.text.trim(),
      );

      if (result['success'] == true) {
        _commentController.clear();
        await _loadComments();
        _showSuccess('Komentar berhasil ditambahkan');
      } else {
        _showError(result['message'] ?? 'Gagal menambahkan komentar');
      }
    } catch (e) {
      _showError('Error: $e');
    } finally {
      setState(() {
        sendingComment = false;
      });
    }
  }

  Future<void> _updateComment() async {
    if (editingCommentId == null || _commentController.text.trim().isEmpty)
      return;

    setState(() {
      sendingComment = true;
      commentError = null;
    });

    try {
      final result = await LocalArtikelService.updateComment(
        commentId: editingCommentId!,
        content: _commentController.text.trim(),
      );

      if (result['success'] == true) {
        _commentController.clear();
        editingCommentId = null;
        await _loadComments();
        _showSuccess('Komentar berhasil diupdate');
      } else {
        _showError(result['message'] ?? 'Gagal mengupdate komentar');
      }
    } catch (e) {
      _showError('Error: $e');
    } finally {
      setState(() {
        sendingComment = false;
      });
    }
  }

  Future<void> _deleteComment(int commentId) async {
    try {
      final result = await LocalArtikelService.deleteComment(commentId);

      if (result['success'] == true) {
        await _loadComments();
        _showSuccess('Komentar berhasil dihapus');
      } else {
        _showError(result['message'] ?? 'Gagal menghapus komentar');
      }
    } catch (e) {
      _showError('Error: $e');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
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
      bottomNavigationBar: const BottomNavBar(currentIndex: 0),
      body: SafeArea(
        child: FutureBuilder<Artikel?>(
          future: artikelFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFF7AD8FE)),
              );
            } else if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 48,
                    ),
                    const SizedBox(height: 16),
                    Text('Gagal memuat artikel: ${snapshot.error}'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadData,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              );
            } else if (!snapshot.hasData || snapshot.data == null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.article_outlined,
                      size: 60,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 16),
                    const Text('Artikel tidak ditemukan'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Kembali'),
                    ),
                  ],
                ),
              );
            }

            final artikel = snapshot.data!;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Article Title
                  Text(
                    artikel.title,
                    style: GoogleFonts.kanit(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Article Meta Info
                  Row(
                    children: [
                      Text(
                        'Oleh: ${artikel.author}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        artikel.formattedDate,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Article Category
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF7AD8FE).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      artikel.category,
                      style: const TextStyle(
                        color: Color(0xFF7AD8FE),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Article Image - CHANGED: use Image.asset if available
                  Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFF7AD8FE).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child:
                          artikel.images.isNotEmpty
                              ? Image.asset(
                                artikel.images.first.path,
                                fit: BoxFit.cover,
                                width: double.infinity,
                              )
                              : const Center(
                                child: Icon(
                                  Icons.article_outlined,
                                  size: 80,
                                  color: Color(0xFF7AD8FE),
                                ),
                              ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Article Content
                  Text(
                    artikel.content,
                    style: const TextStyle(fontSize: 16, height: 1.6),
                  ),

                  // Comments Section
                  const Divider(),
                  const SizedBox(height: 16),

                  Text(
                    'Komentar (${comments.length})',
                    style: GoogleFonts.kanit(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Comment Input
                  TextField(
                    controller: _commentController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText:
                          editingCommentId == null
                              ? 'Tulis komentar Anda...'
                              : 'Edit komentar Anda...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                      contentPadding: const EdgeInsets.all(16),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7AD8FE),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed:
                            sendingComment
                                ? null
                                : () {
                                  if (editingCommentId == null) {
                                    _addComment();
                                  } else {
                                    _updateComment();
                                  }
                                },
                        child:
                            sendingComment
                                ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                                : Text(
                                  editingCommentId == null
                                      ? 'Kirim Komentar'
                                      : 'Update Komentar',
                                  style: const TextStyle(color: Colors.white),
                                ),
                      ),
                      if (editingCommentId != null)
                        Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: TextButton(
                            onPressed: () {
                              setState(() {
                                editingCommentId = null;
                                _commentController.clear();
                              });
                            },
                            child: const Text('Batal'),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Comments List
                  loadingComments
                      ? const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF7AD8FE),
                        ),
                      )
                      : commentError != null
                      ? Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.red[50],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline, color: Colors.red),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                commentError!,
                                style: const TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      )
                      : comments.isEmpty
                      ? Center(
                        child: Column(
                          children: [
                            const Icon(
                              Icons.comment_outlined,
                              size: 60,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Belum ada komentar',
                              style: TextStyle(color: Colors.grey),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Jadilah yang pertama berkomentar!',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      )
                      : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: comments.length,
                        itemBuilder: (context, index) {
                          final comment = comments[index];
                          final canEdit = _currentUserId == comment.userId;

                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            elevation: 1,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        comment.user?['name'] ??
                                            _currentUserName ??
                                            'Anonymous',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                      if (canEdit)
                                        Row(
                                          children: [
                                            IconButton(
                                              icon: const Icon(
                                                Icons.edit,
                                                size: 18,
                                                color: Colors.blue,
                                              ),
                                              onPressed: () {
                                                setState(() {
                                                  editingCommentId = comment.id;
                                                  _commentController.text =
                                                      comment.content;
                                                });
                                              },
                                            ),
                                            IconButton(
                                              icon: const Icon(
                                                Icons.delete,
                                                size: 18,
                                                color: Colors.red,
                                              ),
                                              onPressed: () {
                                                showDialog(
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
                                                              _deleteComment(
                                                                comment.id,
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
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    comment.content,
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    comment.formattedDate,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                  const SizedBox(height: 40),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
