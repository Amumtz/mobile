import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'post_meditasi.dart';

class PlayerMeditasiPage extends StatefulWidget {
  final Map<String, dynamic> meditation;

  const PlayerMeditasiPage({super.key, required this.meditation});

  @override
  State<PlayerMeditasiPage> createState() => _PlayerMeditasiPageState();
}

class _PlayerMeditasiPageState extends State<PlayerMeditasiPage> {
  bool isPlaying = false;
  double progressValue = 0.3; // Example progress value
  bool _isFavorited = false;

  int _extractMinutes(String? raw) {
    if (raw == null || raw.isEmpty) return 0;
    // Try to find a number in the string (handles "45 min", "45:30", "45")
    final m = RegExp(r'(\d+)').firstMatch(raw);
    if (m != null) {
      try {
        return int.parse(m.group(1)!);
      } catch (_) {
        return 0;
      }
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    // Safely compute total minutes (avoid crash on unexpected formats)
    final totalMinutes = _extractMinutes(
      widget.meditation['duration']?.toString(),
    );
    final displayedMinutes = (progressValue * totalMinutes).round();

    return Scaffold(
      backgroundColor: const Color(0xFF7AD8FE).withOpacity(0.1),
      body: SafeArea(
        child: Column(
          children: [
            // Top controls row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(
                      _isFavorited ? Icons.favorite : Icons.favorite_border,
                      color: _isFavorited ? Colors.red : Colors.grey[800],
                    ),
                    onPressed:
                        () => setState(() => _isFavorited = !_isFavorited),
                  ),
                ],
              ),
            ),

            // Main content — make scrollable and flexible so it won't overflow
            Flexible(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 8,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Artwork
                    Container(
                      width: 250,
                      height: 250,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            spreadRadius: 3,
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.asset(
                          widget.meditation['image'],
                          fit: BoxFit.cover,
                          errorBuilder:
                              (_, __, ___) => Container(
                                color: Colors.grey[200],
                                child: const Icon(
                                  Icons.music_note,
                                  size: 64,
                                  color: Colors.grey,
                                ),
                              ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Title & category
                    Text(
                      widget.meditation['title'] ?? '-',
                      style: GoogleFonts.kanit(
                        fontSize: 22,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.meditation['category'] ?? '',
                      style: GoogleFonts.kanit(
                        fontSize: 14,
                        color: Colors.grey[200],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Slider + times
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Column(
                        children: [
                          Slider(
                            value: progressValue.clamp(0.0, 1.0),
                            onChanged: (value) {
                              setState(() {
                                progressValue = value;
                              });
                            },
                            activeColor: const Color(0xFF7AD8FE),
                            inactiveColor: Colors.grey[300],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '$displayedMinutes min',
                                style: GoogleFonts.kanit(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                widget.meditation['duration'] ?? '',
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

                    const SizedBox(height: 20),

                    // Playback controls
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.skip_previous, size: 30),
                          color: Colors.white,
                          onPressed: () {
                            // implement previous logic if needed
                          },
                        ),
                        const SizedBox(width: 30),
                        IconButton(
                          icon: Icon(
                            isPlaying
                                ? Icons.pause_circle_filled
                                : Icons.play_circle_fill,
                            size: 60,
                            color: const Color(0xFF7AD8FE),
                          ),
                          onPressed:
                              () => setState(() => isPlaying = !isPlaying),
                        ),
                        const SizedBox(width: 30),
                        IconButton(
                          icon: const Icon(Icons.skip_next, size: 30),
                          color: Colors.white,
                          onPressed: () {
                            // implement next logic if needed
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                    // Extra spacing so scroll area can shrink comfortably on small screens
                  ],
                ),
              ),
            ),

            // Bottom action button (fixed at bottom)
            Padding(
              padding: const EdgeInsets.all(20),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7AD8FE),
                  padding: const EdgeInsets.symmetric(
                    vertical: 15,
                    horizontal: 30,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) =>
                              PostMeditasiPage(meditation: widget.meditation),
                    ),
                  );
                },
                child: Text(
                  'Selesai Meditasi',
                  style: GoogleFonts.kanit(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
