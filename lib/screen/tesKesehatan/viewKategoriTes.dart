import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:harmonease/screen/beranda/beranda_screen.dart';
import 'package:harmonease/screen/tesKesehatan/detailTes.dart';

class KategoriTesPage extends StatelessWidget {
  const KategoriTesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Test Kesehatan Mental',
          style: GoogleFonts.kanit(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => Beranda()),
            );
          }
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.search),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.lightBlue[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Pengen tau kesehatan mentalmu?\nCoba tes kesehatan mentalmu sekarang!',
                      style: GoogleFonts.kanit(fontSize: 16),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: screenWidth * 0.3,
                    height: screenWidth * 0.3,
                    child: Image.asset(
                      'assets/images/kategori (1).png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ],
              ),
            ),
            // Filter Chips
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _FilterChip(label: "All", selected: true),
                    _FilterChip(label: "Popular"),
                    _FilterChip(label: "Personality"),
                    _FilterChip(label: "Mental Wellbeing"),
                  ],
                ),
              ),
            ),
            // List Tes
            ListView(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: const [
                _TesKesMenCard(
                  name: 'Personality Test',
                  duration: '6 mins',
                  questions: '40 questions',
                  image: 'assets/images/kategori (1).png',
                ),
                _TesKesMenCard(
                  name: 'Depression Test',
                  duration: '8 mins',
                  questions: '50 questions',
                  image: 'assets/images/kategori (1).png',
                ),
                _TesKesMenCard(
                  name: 'Stress Test',
                  duration: '7 mins',
                  questions: '60 questions',
                  image: 'assets/images/kategori (1).png',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;

  const _FilterChip({required this.label, this.selected = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: selected ? Colors.black : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Text(
        label,
        style: GoogleFonts.kanit(
          color: selected ? Colors.white : Colors.black,
          fontSize: 14,
        ),
      ),
    );
  }
}

class _TesKesMenCard extends StatelessWidget {
  final String name;
  final String duration;
  final String questions;
  final String image;

  const _TesKesMenCard({
    required this.name,
    required this.duration,
    required this.questions,
    required this.image,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(image, width: 80, height: 80, fit: BoxFit.cover),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: GoogleFonts.kanit(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('$duration  •  $questions', style: GoogleFonts.kanit(color: Colors.grey[700], fontSize: 13)),
                ],
              ),
            ),
            GestureDetector(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const DetailTesPage()));
              },
              child: Image.asset('assets/images/arrowRight.png', width: 24, height: 24),
            ),
          ],
        ),
      ),
    );
  }
}