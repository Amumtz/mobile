import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:convert';
import '../../screen/artikel/artikelView.dart';
import '../../screen/artikel/recommendation_page.dart';
import '../konsultasi/daftarpsikolog.dart';
import '../../screen/tesKesehatan/viewKategoriTes.dart';
import '../artikel/artikelHome.dart';
import '../../screen/podcast/podcastKategori.dart';
import '../video/videoKategori.dart';
import '../meditasi/meditasi_home.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../../service/shared_preferences_service.dart';
import 'notification_modal.dart';

class Beranda extends StatefulWidget {
  const Beranda({super.key});

  @override
  State<Beranda> createState() => _BerandaState();
}

class _BerandaState extends State<Beranda> {
  // ganti tipe list agar dapat menyimpan isRead dan id
  List<Map<String, dynamic>> _notifications = [];

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  // load notifications dari SharedPreferences, pastikan setiap item memiliki id & isRead
  Future<void> _loadNotifications() async {
    final raw =
        await SharedPreferencesService.getStringList('notifications') ?? [];
    final parsed = <Map<String, dynamic>>[];
    for (var i = 0; i < raw.length; i++) {
      final s = raw[i];
      try {
        final Map<String, dynamic> m = jsonDecode(s) as Map<String, dynamic>;
        // jika tidak ada id, buat id deterministik sementara (akan disimpan kembali)
        final id =
            m['id'] ??
            (DateTime.now().millisecondsSinceEpoch + i); // unik jika belum ada
        parsed.add({
          'id': id,
          'title': m['title']?.toString() ?? '',
          'desc': m['desc']?.toString() ?? '',
          'time': m['time']?.toString() ?? '',
          'isRead': m['isRead'] == true || m['isRead'] == 'true',
          'type': m['type']?.toString() ?? 'default',
          // optional: keep any extra fields (like consultation_id) if present
          ...m.map((k, v) => MapEntry(k, v)),
        });
      } catch (e) {
        // ignore parse error
      }
    }
    setState(() => _notifications = parsed);
    // persist back so generated ids/isRead are stored
    await _saveNotificationsToPrefs();
  }

  // simpan list notifikasi kembali ke SharedPreferences (sebagai list of json strings)
  Future<void> _saveNotificationsToPrefs() async {
    final toSave =
        _notifications.map((n) {
          // simpan hanya field yang relevan, tapi biarkan extra fields juga
          return jsonEncode({
            'id': n['id'],
            'title': n['title'],
            'desc': n['desc'],
            'time': n['time'],
            'isRead': n['isRead'] == true,
            'type': n['type'] ?? 'default',
            // jika ada field lain (contoh: consultation_id), sertakan juga
            ...n.entries
                .where(
                  (e) =>
                      !{
                        'id',
                        'title',
                        'desc',
                        'time',
                        'isRead',
                        'type',
                      }.contains(e.key),
                )
                .fold<Map<String, dynamic>>({}, (acc, e) {
                  acc[e.key] = e.value;
                  return acc;
                }),
          });
        }).toList();
    await SharedPreferencesService.saveStringList('notifications', toSave);
  }

  // tandai notifikasi spesifik sebagai dibaca; dipanggil oleh NotificationModal
  Future<void> _markNotificationAsRead(int? id) async {
    if (id == null) return;
    final idx = _notifications.indexWhere((n) => n['id'] == id);
    if (idx == -1) return;
    if (_notifications[idx]['isRead'] == true) return;
    setState(() => _notifications[idx]['isRead'] = true);
    await _saveNotificationsToPrefs();
  }

  // tandai semua notifikasi sebagai dibaca
  Future<void> _markAllNotificationsAsRead() async {
    var changed = false;
    for (var n in _notifications) {
      if (n['isRead'] != true) {
        n['isRead'] = true;
        changed = true;
      }
    }
    if (changed) {
      setState(() {});
      await _saveNotificationsToPrefs();
    }
  }

  void _showAllCategories(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => Container(
            height: MediaQuery.of(context).size.height * 0.85,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
            ),
            child: Column(
              children: [
                // Draggable handle
                Container(
                  width: 60,
                  height: 5,
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 25,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'All Categories',
                        style: GoogleFonts.kanit(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),

                // Content
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: GridView.count(
                      padding: const EdgeInsets.only(bottom: 20),
                      crossAxisCount: 3,
                      childAspectRatio: 0.85,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 15,
                      children: [
                        _buildCategoryItem(
                          imagePath: 'assets/images/kategori (5).png',
                          label: 'Tes Kesehatan',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => KategoriTesPage(),
                              ),
                            );
                          },
                        ),
                        _buildCategoryItem(
                          imagePath: 'assets/images/kategori (3).png',
                          label: 'Konsultasi',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => DaftarPsikolog(),
                              ),
                            );
                          },
                        ),
                        _buildCategoryItem(
                          imagePath: 'assets/images/kategori (2).png',
                          label: 'Meditasi',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => MeditasiHomePage(),
                              ),
                            );
                          },
                        ),
                        _buildCategoryItem(
                          imagePath: 'assets/images/kategori (4).png',
                          label: 'Artikel',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ArtikelPage(),
                              ),
                            );
                          },
                        ),
                        _buildCategoryItem(
                          imagePath: 'assets/images/kategori (1).png',
                          label: 'Podcast',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => DiscoverPage(),
                              ),
                            );
                          },
                        ),
                        _buildCategoryItem(
                          imagePath: 'assets/images/kategori (7).png',
                          label: 'Video',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => VideoKategoriPage(),
                              ),
                            );
                          },
                        ),
                        _buildCategoryItem(
                          imagePath: 'assets/images/kategori (6).png',
                          label: 'Wisata',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => RecommendationPage(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
    );
  }

  void _showNotificationModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder:
          (context) => NotificationModal(
            notifications: _notifications,
            onMarkAsRead: _markNotificationAsRead,
            onMarkAllAsRead: _markAllNotificationsAsRead,
          ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF7AD8FE),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            automaticallyImplyLeading: false,
            expandedHeight: 200,
            backgroundColor: const Color(0xFF7AD8FE),
            actions: [
              IconButton(
                icon: const Icon(
                  Icons.notifications,
                  color: Colors.white,
                  size: 28,
                ),
                onPressed: _showNotificationModal,
                tooltip: 'Lihat Notifikasi',
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    'https://firebasestorage.googleapis.com/v0/b/codeless-app.appspot.com/o/projects%2F0Rvjcy1OR9Q_Wgp2LFGg%2F2caebb204f655ce1502734c0d2c57af51063a368Artwork%2FBanner1.png?alt=media&token=c5763bf3-75cd-4b72-a6bc-3ab8265983b7',
                    fit: BoxFit.cover,
                  ),
                  Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 40, right: 20),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Image.network(
                            'https://storage.googleapis.com/codeless-app.appspot.com/uploads%2Fimages%2F0Rvjcy1OR9Q_Wgp2LFGg%2F18ae24a6-6dde-4f39-a8f6-76ad3221d83c.png',
                            width: 20,
                            height: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(40),
                topRight: Radius.circular(40),
              ),
              child: Container(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 30),

                      // Kategori Section - Updated with onTap
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 25),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Kategori',
                              style: GoogleFonts.kanit(
                                fontSize: 22,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => _showAllCategories(context),
                              child: Text(
                                'See All',
                                style: GoogleFonts.kanit(
                                  fontSize: 16,
                                  color: Colors.black.withOpacity(0.7),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Kategori Images Grid
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildCategoryItem(
                              imagePath: 'assets/images/kategori (5).png',
                              label: 'Tes Kesehatan',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => KategoriTesPage(),
                                  ),
                                );
                              },
                            ),
                            _buildCategoryItem(
                              imagePath: 'assets/images/kategori (3).png',
                              label: 'Konsultasi',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => DaftarPsikolog(),
                                  ),
                                );
                              },
                            ),
                            _buildCategoryItem(
                              imagePath: 'assets/images/kategori (2).png',
                              label: 'Meditasi',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => MeditasiHomePage(),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 40),

                      // Rekomendasi Artikel Section
                      _buildSectionHeader(
                        title: 'Rekomendasi Artikel',
                        padding: const EdgeInsets.symmetric(horizontal: 25),
                      ),

                      const SizedBox(height: 20),

                      // Artikel Grid
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 25),
                        child: Column(
                          children: [
                            // First row of articles
                            _buildArticleRow(
                              context,
                              leftImage: 'assets/images/artikel (1).png',
                              leftTitle: 'Hubungan Sosial',
                              leftDesc:
                                  'Strategi Menghadapi Penolakan dan Membangun Ketahanan Diri',
                              rightImage: 'assets/images/artikel (8).png',
                              rightTitle: 'Peningkatan Diri',
                              rightDesc:
                                  'Menumbuhkan Rasa Syukur: Cara Meningkatkan Kepuasan Hidup',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) => ArtikelView(artikelId: 2),
                                  ),
                                );
                              },
                            ),

                            const SizedBox(height: 25),

                            _buildArticleRow(
                              context,
                              leftImage: 'assets/images/artikel (3).png',
                              leftTitle: 'Kesehatan Mental',
                              leftDesc:
                                  'Memahami dan Mengelola Stres dalam Kehidupan Sehari-hari',
                              rightImage: 'assets/images/artikel (4).png',
                              rightTitle: 'Pengembangan Diri',
                              rightDesc:
                                  'Teknik Membangun Kebiasaan Positif yang Bertahan Lama',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) => ArtikelView(artikelId: 10),
                                  ),
                                );
                              },
                            ),

                            const SizedBox(height: 25),

                            _buildArticleRow(
                              context,
                              leftImage: 'assets/images/artikel (5).png',
                              leftTitle: 'Kesehatan Mental',
                              leftDesc:
                                  'Memahami dan Mengelola Stres dalam Kehidupan Sehari-hari',
                              rightImage: 'assets/images/artikel (6).png',
                              rightTitle: 'Pengembangan Diri',
                              rightDesc:
                                  'Teknik Membangun Kebiasaan Positif yang Bertahan Lama',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) => ArtikelView(artikelId: 11),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),

      // Bottom Navigation Bar
      bottomNavigationBar: const BottomNavBar(
        currentIndex: 0,
      ), // 0 untuk halaman Beranda
    );
  }

  // Helper widget for section headers
  Widget _buildSectionHeader({
    required String title,
    String? actionText,
    EdgeInsetsGeometry? padding,
  }) {
    return Padding(
      padding: padding ?? EdgeInsets.zero,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: GoogleFonts.kanit(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          if (actionText != null)
            Text(
              actionText,
              style: GoogleFonts.kanit(
                fontSize: 16,
                color: Colors.black.withOpacity(0.7),
              ),
            ),
        ],
      ),
    );
  }

  // Helper widget for category items
  Widget _buildCategoryItem({
    required String imagePath,
    required String label,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(
        12,
      ), // Sesuaikan dengan borderRadius image
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              imagePath,
              width: 80,
              height: 80,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.kanit(fontSize: 14, color: Colors.black),
          ),
        ],
      ),
    );
  }

  // Helper widget for article rows
  Widget _buildArticleRow(
    BuildContext context, {
    required String leftImage,
    required String leftTitle,
    required String leftDesc,
    required String rightImage,
    required String rightTitle,
    required String rightDesc,
    required Function() onTap,
  }) {
    return Row(
      children: [
        Expanded(
          child: _buildArticleItem(
            imagePath: leftImage,
            title: leftTitle,
            description: leftDesc,
            onTap: onTap,
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: _buildArticleItem(
            imagePath: rightImage,
            title: rightTitle,
            description: rightDesc,
          ),
        ),
      ],
    );
  }

  // Helper widget for article items
  Widget _buildArticleItem({
    required String imagePath,
    required String title,
    required String description,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              imagePath,
              width: double.infinity,
              height: 120,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: GoogleFonts.kanit(
              fontSize: 12,
              color: Colors.black.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: GoogleFonts.kanit(
              fontSize: 14,
              height: 1.3,
              color: Colors.black,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // Helper widget for bottom navigation bar
}

extension on Map<String, String> {
  set isRead(bool isRead) {}
}
