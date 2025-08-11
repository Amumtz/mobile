import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'detail_meditasi.dart';

class MeditasiHomePage extends StatelessWidget {
  const MeditasiHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Meditasi',
          style: GoogleFonts.kanit(
            fontSize: 22,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Kategori Meditasi',
              style: GoogleFonts.kanit(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 15),
            _buildCategoryRow(),
            const SizedBox(height: 30),
            Text(
              'Rekomendasi Untukmu',
              style: GoogleFonts.kanit(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 15),
            _buildMeditationList(context),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildCategoryItem('Tenang Pikiran', 'assets/images/meditasi (1).png'),
          const SizedBox(width: 10),
          _buildCategoryItem('Tidur Nyenyak', 'assets/images/meditasi (4).png'),
          const SizedBox(width: 10),
          _buildCategoryItem('Redakan Cemas', 'assets/images/meditasi (3).png'),
          const SizedBox(width: 10),
          _buildCategoryItem('Fokus & Produktif', 'assets/images/meditasi (2).png'),
        ],
      ),
    );
  }

  Widget _buildCategoryItem(String title, String imagePath) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(
            imagePath,
            width: 100,
            height: 100,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: GoogleFonts.kanit(fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildMeditationList(BuildContext context) {
    final List<Map<String, dynamic>> meditations = [
      {
        'title': 'Pernapasan Dasar',
        'duration': '5 menit',
        'image': 'assets/images/meditasi (1).png',
        'description': 'Meditasi singkat untuk menenangkan pikiran dan fokus pada pernapasan.',
        'category': 'Tenang Pikiran'
      },
      {
        'title': 'Tidur Nyenyak',
        'duration': '10 menit',
        'image': 'assets/images/meditasi (4).png',
        'description': 'Panduan relaksasi untuk membantu Anda tertidur dengan nyenyak.',
        'category': 'Tidur Nyenyak'
      },
      {
        'title': 'Redakan Kecemasan',
        'duration': '8 menit',
        'image': 'assets/images/meditasi (3).png',
        'description': 'Teknik untuk mengurangi kecemasan dan menenangkan pikiran.',
        'category': 'Redakan Cemas'
      },
      {
        'title': 'Fokus Pagi Hari',
        'duration': '7 menit',
        'image': 'assets/images/meditasi (2).png',
        'description': 'Mulai hari Anda dengan fokus dan energi positif.',
        'category': 'Fokus & Produktif'
      },
    ];

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: meditations.length,
      itemBuilder: (context, index) {
        return _buildMeditationCard(context, meditations[index]);
      },
    );
  }

  Widget _buildMeditationCard(BuildContext context, Map<String, dynamic> meditation) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailMeditasiPage(meditation: meditation),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  meditation['image'],
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meditation['title'],
                      style: GoogleFonts.kanit(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      meditation['category'],
                      style: GoogleFonts.kanit(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(Icons.timer_outlined, size: 14, color: Colors.grey),
                        const SizedBox(width: 5),
                        Text(
                          meditation['duration'],
                          style: GoogleFonts.kanit(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(Icons.play_circle_fill, color: Theme.of(context).primaryColor, size: 30),
            ],
          ),
        ),
      ),
    );
  }
}