import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'booking_jadwal.dart';
import 'konsultasi.dart';
import '../../model/psikolog.dart';

class DetailPsikolog extends StatefulWidget {
  final Psychologist psychologist;

  const DetailPsikolog({super.key, required this.psychologist});

  @override
  State<DetailPsikolog> createState() => _DetailPsikologState();
}

class _DetailPsikologState extends State<DetailPsikolog> {
  bool isFavorited = false;

  @override
  Widget build(BuildContext context) {
    final psychologist = widget.psychologist;
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300.0,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Image.asset(
                psychologist.imagePath, // Ubah dari network ke asset
                fit: BoxFit.cover,
                errorBuilder:
                    (context, error, stackTrace) => Container(
                      color: Colors.grey[200],
                      child: const Icon(
                        Icons.person,
                        size: 100,
                        color: Colors.grey,
                      ),
                    ),
              ),
            ),
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.7),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back, color: Colors.black),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.7),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isFavorited ? Icons.favorite : Icons.favorite_border,
                    color: isFavorited ? Colors.red : Colors.black,
                  ),
                ),
                onPressed: () {
                  setState(() {
                    isFavorited = !isFavorited;
                  });
                },
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nama & Rating
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Nama psikolog dengan max width dan ellipsis
                      Expanded(
                        child: Text(
                          psychologist.name,
                          style: GoogleFonts.kanit(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Rating
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE3F6FD),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.star,
                              color: Colors.amber,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              psychologist.rating.toString(),
                              style: GoogleFonts.kanit(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Spesialisasi
                  Text(
                    psychologist.specialization,
                    style: GoogleFonts.kanit(
                      fontSize: 14,
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Tampilkan tags spesialisasi (jika ada)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children:
                        psychologist.tags
                            .map((tag) => _buildSpecializationChip(tag))
                            .toList(),
                  ),
                  const SizedBox(height: 24),
                  // Tentang Psikolog
                  Text(
                    'Tentang Psikolog',
                    style: GoogleFonts.kanit(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${psychologist.name} adalah ${psychologist.specialization.toLowerCase()} dengan pengalaman lebih dari ${psychologist.experience} tahun dalam menangani berbagai masalah mental seperti ${psychologist.tags.join(', ').toLowerCase()}.',
                    style: GoogleFonts.kanit(
                      fontSize: 14,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Spesialisasi
                  Text(
                    'Spesialisasi',
                    style: GoogleFonts.kanit(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Tampilkan spesialisasi utama dari API
                  Text(
                    psychologist.specialization,
                    style: GoogleFonts.kanit(
                      fontSize: 14,
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Tampilkan tags spesialisasi (jika ada)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children:
                        psychologist.tags
                            .map((tag) => _buildSpecializationChip(tag))
                            .toList(),
                  ),
                  const SizedBox(height: 24),
                  // Jadwal Praktik
                  Text(
                    'Jadwal Praktik',
                    style: GoogleFonts.kanit(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildScheduleItem('Senin', '09:00 - 17:00 WIB'),
                  _buildScheduleItem('Rabu', '09:00 - 17:00 WIB'),
                  _buildScheduleItem('Jumat', '09:00 - 17:00 WIB'),
                  _buildScheduleItem('Sabtu', '10:00 - 15:00 WIB'),
                  const SizedBox(height: 24),
                  // Biaya Konsultasi
                  Text(
                    'Biaya Konsultasi',
                    style: GoogleFonts.kanit(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildPriceCard(
                    'Sesi 30 Menit',
                    'Rp ${psychologist.price ~/ 2}',
                  ),
                  const SizedBox(height: 8),
                  _buildPriceCard('Sesi 60 Menit', 'Rp ${psychologist.price}'),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) =>
                              BookingJadwal(psychologist: psychologist),
                    ),
                  ).then((success) {
                    if (success == true) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Konsultasi berhasil dibuat'),
                        ),
                      );
                    }
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7AD8FE),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  'Buat Janji',
                  style: GoogleFonts.kanit(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  // Navigate to chat/consultation screen
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) =>
                              ConsultationScreen(psychologist: psychologist),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF7AD8FE)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  'Chat Sekarang',
                  style: GoogleFonts.kanit(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF7AD8FE),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF7AD8FE)),
        const SizedBox(width: 4),
        Text(
          text,
          style: GoogleFonts.kanit(fontSize: 12, color: Colors.grey[700]),
        ),
      ],
    );
  }

  Widget _buildSpecializationChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F6FD),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: GoogleFonts.kanit(fontSize: 12, color: const Color(0xFF0077B6)),
      ),
    );
  }

  Widget _buildScheduleItem(String day, String time) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            day,
            style: GoogleFonts.kanit(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          Text(
            time,
            style: GoogleFonts.kanit(fontSize: 14, color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceCard(String duration, String price) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            duration,
            style: GoogleFonts.kanit(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          Text(
            price,
            style: GoogleFonts.kanit(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF0077B6),
            ),
          ),
        ],
      ),
    );
  }
}
