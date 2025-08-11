import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:harmonease/screen/tesKesehatan/soalTes.dart';

class DetailTesPage extends StatelessWidget {
  const DetailTesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          }
        )
        ,
        title: Text('Test Detail', style: GoogleFonts.kanit(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: const [
          Padding(padding: EdgeInsets.only(right: 12), child: Icon(Icons.favorite_border)),
          Padding(padding: EdgeInsets.only(right: 16), child: Icon(Icons.share)),
        ],
      ),
      body: Column(
        children: [
          // Gambar utama
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              'assets/images/kategori (1).png',
              width: double.infinity,
              height: 200,
              fit: BoxFit.cover,
            ),
          ),

          // Konten
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    Text('Personality Assessment Test',
                        style: GoogleFonts.kanit(fontSize: 20, fontWeight: FontWeight.bold)),

                    const SizedBox(height: 12),
                    Row(
                      children: const [
                        _InfoChip(text: '15 mins'),
                        SizedBox(width: 8),
                        _InfoChip(text: '120 questions'),
                      ],
                    ),

                    const SizedBox(height: 16),
                    Text(
                      'The Personality Assessment Test is designed to provide you with insights into your unique personality traits, preferences, and behaviors. '
                      'This comprehensive test consists of 50 thoughtfully crafted questions that cover various aspects of your personality, including your communication style, social tendencies, decision-making process, and more.\n\n'
                      'Throughout the assessment, you\'ll be presented with a series of scenarios, statements, and hypothetical situations.',
                      style: GoogleFonts.kanit(fontSize: 14, height: 1.5, color: Colors.grey[800]),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Tombol Start
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8DA05A),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const TestQuestionPage()));
                },
                child: Text('Start', style: GoogleFonts.kanit(fontSize: 16, color: Colors.white)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String text;

  const _InfoChip({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: GoogleFonts.kanit(fontSize: 13, color: Colors.black)),
    );
  }
}
