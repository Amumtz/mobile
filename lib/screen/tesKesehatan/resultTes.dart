import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:harmonease/screen/tesKesehatan/viewKategoriTes.dart';

class TestResultPage extends StatelessWidget {
  const TestResultPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEDF2E0),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),

            // Header dan ikon tutup
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close, size: 24),
                    onPressed: () {
                    Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => KategoriTesPage()),
                      );
                    },
                  ),
                  const Spacer(),
                  const SizedBox(width: 24), // untuk sejajar dgn icon kiri
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Ilustrasi dan label
            Image.asset('assets/images/artikel (1).png', height: 100), // Ganti sesuai lokasi asset Anda
            const SizedBox(height: 8),
            Text('Adventurer',
                style: GoogleFonts.kanit(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('ISFP-A',
                style: GoogleFonts.kanit(fontSize: 16, color: Colors.black54)),
            const SizedBox(height: 4),
            Text('Explorer • Confident Individualism',
                style: GoogleFonts.kanit(fontSize: 14, color: Colors.black45)),

            const SizedBox(height: 24),

            // Hasil kepribadian
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  _buildTraitRow('Extraverted', 24, 'Introverted', 76, Colors.blue),
                  _buildTraitRow('Intuitive', 17, 'Observant', 83, Colors.orange),
                  _buildTraitRow('Thinking', 56, 'Feeling', 44, Colors.green),
                  _buildTraitRow('Judging', 40, 'Prospecting', 60, Colors.purple),
                  _buildTraitRow('Assertive', 54, 'Turbulent', 46, Colors.red),
                ],
              ),
            ),

            // Tombol aksi
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // Simpan hasil
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                          side: BorderSide(color: Colors.grey.shade300),
                        ),
                      ),
                      child: Text('Save',
                          style: GoogleFonts.kanit(color: Colors.grey.shade700)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // Bagikan hasil
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8DA05A),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: Text('Share Results',
                          style: GoogleFonts.kanit(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTraitRow(String leftLabel, int leftValue, String rightLabel, int rightValue, Color color) {
    return Column(
      children: [
        Row(
          children: [
            Text('$leftValue%', style: GoogleFonts.kanit(fontSize: 14, color: color)),
            const Spacer(),
            Text('$rightValue%', style: GoogleFonts.kanit(fontSize: 14, color: color)),
          ],
        ),
        Row(
          children: [
            Text(leftLabel, style: GoogleFonts.kanit(fontSize: 14, color: color)),
            const Spacer(),
            Text(rightLabel, style: GoogleFonts.kanit(fontSize: 14, color: color)),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: rightValue / 100,
          backgroundColor: Colors.grey.shade300,
          valueColor: AlwaysStoppedAnimation<Color>(color),
          minHeight: 6,
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
