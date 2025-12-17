import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
// import '../screen/tesKesehatan/viewKategoriTes.dart';
// import '../screen/konsultasi/daftarpsikolog.dart';
// import '../screen/meditasi/meditasi_home.dart';
import '../screen/artikel/artikelKategori.dart';
// import '../screen/podcast/podcastKategori.dart';
// import '../screen/video/videoKategori.dart';
import '../screen/artikel/recommendation_page.dart';

class CategoryModalSheet extends StatelessWidget {
  const CategoryModalSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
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
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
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
                  _CategoryItem(
                    imagePath: 'assets/images/kategori (5).png',
                    label: 'Tes Kesehatan',
                    // onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => KategoriTesPage())),
                  ),
                  _CategoryItem(
                    imagePath: 'assets/images/kategori (3).png',
                    label: 'Konsultasi',
                    // onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DaftarPsikolog())),
                  ),
                  _CategoryItem(
                    imagePath: 'assets/images/kategori (2).png',
                    label: 'Meditasi',
                    // onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MeditasiHomePage())),
                  ),
                  _CategoryItem(
                    imagePath: 'assets/images/kategori (4).png',
                    label: 'Artikel',
                    // onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ArtikelPage())),
                  ),
                  _CategoryItem(
                    imagePath: 'assets/images/kategori (1).png',
                    label: 'Podcast',
                    // onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DiscoverPage())),
                  ),
                  _CategoryItem(
                    imagePath: 'assets/images/kategori (7).png',
                    label: 'Video',
                    // onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => VideoKategoriPage())),
                  ),
                  _CategoryItem(
                    imagePath: 'assets/images/kategori (6).png',
                    label: 'Wisata',
                    // onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RecommendationPage())),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryItem extends StatelessWidget {
  final String imagePath;
  final String label;
  final VoidCallback? onTap;
  const _CategoryItem({required this.imagePath, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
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
}