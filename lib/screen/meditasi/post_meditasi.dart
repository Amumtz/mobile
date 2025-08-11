import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../beranda/beranda_screen.dart';

class PostMeditasiPage extends StatelessWidget {
  final Map<String, dynamic> meditation;

  const PostMeditasiPage({super.key, required this.meditation});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: const Color(0xFF7AD8FE).withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  size: 80,
                  color: Color(0xFF7AD8FE),
                ),
              ),
              const SizedBox(height: 30),
              Text(
                'Meditasi Selesai!',
                style: GoogleFonts.kanit(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                'Anda telah menyelesaikan\n${meditation['title']}',
                textAlign: TextAlign.center,
                style: GoogleFonts.kanit(
                  fontSize: 16,
                  color: Colors.grey[600],
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 40),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      'Pencapaian Hari Ini',
                      style: GoogleFonts.kanit(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildAchievementItem('5', 'Hari Berturut-turut'),
                        _buildAchievementItem('120', 'Menit Total'),
                        _buildAchievementItem('3', 'Sesi Hari Ini'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7AD8FE),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Beranda(),
                      ),
                    );
                  },
                  child: Text(
                    'Kembali ke Beranda',
                    style: GoogleFonts.kanit(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              TextButton(
                onPressed: () {
                  // Share functionality
                },
                child: Text(
                  'Bagikan Pencapaian',
                  style: GoogleFonts.kanit(
                    fontSize: 16,
                    color: const Color(0xFF7AD8FE),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAchievementItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.kanit(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF7AD8FE),
          ),
        ),
        Text(
          label,
          style: GoogleFonts.kanit(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}

