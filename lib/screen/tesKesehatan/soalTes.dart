import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:harmonease/screen/tesKesehatan/finalTes.dart';


class TestQuestionPage extends StatefulWidget {
  const TestQuestionPage({super.key});

  @override
  State<TestQuestionPage> createState() => _TestQuestionPageState();
}

class _TestQuestionPageState extends State<TestQuestionPage> {
  int selectedIndex = -1;
  int currentQuestion = 44;
  int totalQuestions = 120;

  final List<String> options = [
    'Strongly Disagree',
    'Disagree',
    'Somewhat Disagree',
    'Neutral',
    'Somewhat Agree',
    'Agree',
    'Strongly Agree',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEDF2E0),
      body: SafeArea(
        child: Column(
          children: [
            // AppBar Mini
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const Icon(Icons.close),
                  const SizedBox(width: 12),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: currentQuestion / totalQuestions,
                      backgroundColor: Colors.grey.shade300,
                      color: const Color(0xFF8DA05A),
                      minHeight: 6,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('$currentQuestion / $totalQuestions',
                      style: GoogleFonts.kanit(fontSize: 14, fontWeight: FontWeight.w500)),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Pertanyaan
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'I prefer spending time alone rather than in large social gatherings.',
                style: GoogleFonts.kanit(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(height: 24),

            // Pilihan jawaban
            Expanded(
              child: ListView.builder(
                itemCount: options.length,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemBuilder: (context, index) {
                  final color = index < 3
                      ? Colors.red
                      : index == 3
                          ? Colors.grey
                          : Colors.green;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedIndex = index;
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: color, width: 2),
                              color: selectedIndex == index ? color : Colors.transparent,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(options[index],
                              style: GoogleFonts.kanit(fontSize: 16, color: Colors.black)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Tombol navigation
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                          side: BorderSide(color: Colors.grey.shade300),
                        ),
                      ),
                      onPressed: () {
                        // aksi previous
                      },
                      child: Text('Previous',
                          style: GoogleFonts.kanit(color: Colors.grey, fontSize: 16)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8DA05A),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: selectedIndex == -1 ? null : () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const TestQuestionFinishPage()));
                      },
                      child: Text('Next',
                          style: GoogleFonts.kanit(color: Colors.white, fontSize: 16)),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
