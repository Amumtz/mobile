import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:harmonease/models/psikolog.dart' show Psychologist;
import '../../services/api_service.dart';
import 'detailpsikolog.dart';
import '../../widgets/bottom_nav_bar.dart';

class DaftarPsikolog extends StatefulWidget {
  const DaftarPsikolog({super.key});

  @override
  State<DaftarPsikolog> createState() => _DaftarPsikologState();
}

class _DaftarPsikologState extends State<DaftarPsikolog> {
  final ApiService _apiService = ApiService();
  late Future<List<Psychologist>> _futurePsikolog;

  @override
  void initState() {
    super.initState();
    _futurePsikolog = _apiService.fetchPsikolog();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Psikolog',
          style: GoogleFonts.kanit(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Section
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/images/bannerPsikolog.png',
                  height: screenHeight * 0.22,
                  width: screenWidth,
                  fit: BoxFit.cover,
                  errorBuilder:
                      (context, error, stackTrace) => Container(
                        height: screenHeight * 0.22,
                        width: screenWidth,
                        color: Colors.grey[200],
                        child: const Icon(
                          Icons.image,
                          size: 50,
                          color: Colors.grey,
                        ),
                      ),
                ),
              ),
            ),
            // Specialist Categories
            Text(
              'Kategori Spesialis',
              style: GoogleFonts.kanit(
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 120,
              child: GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 4,
                childAspectRatio: 0.7,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: [
                  _buildSpecialistCategory(
                    imagePath: 'assets/images/iconpsikolog (2).png',
                    label: 'Klinis',
                  ),
                  _buildSpecialistCategory(
                    imagePath: 'assets/images/iconpsikolog (3).png',
                    label: 'Anak',
                  ),
                  _buildSpecialistCategory(
                    imagePath: 'assets/images/iconpsikolog (4).png',
                    label: 'Konseling',
                  ),
                  _buildSpecialistCategory(
                    imagePath: 'assets/images/iconpsikolog (1).png',
                    label: 'Pendidikan',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Recommended Psychologists
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Rekomendasi Psikolog',
                  style: GoogleFonts.kanit(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Lihat Semua',
                  style: GoogleFonts.kanit(
                    fontSize: 12,
                    color: const Color(0xFF0077B6),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FutureBuilder<List<Psychologist>>(
              future: _futurePsikolog,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF7AD8FE)),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 48,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Gagal memuat data psikolog\n${snapshot.error}',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.kanit(color: Colors.red),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _futurePsikolog = _apiService.fetchPsikolog();
                              });
                            },
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.person_off,
                            size: 48,
                            color: Colors.grey,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Tidak ada data psikolog tersedia',
                            style: GoogleFonts.kanit(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final psychologists = snapshot.data!;
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: psychologists.length,
                  itemBuilder: (context, index) {
                    final psikolog = psychologists[index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) =>
                                    DetailPsikolog(psychologist: psikolog),
                          ),
                        );
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            // Psychologist Image
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.network(
                                psikolog.imagePath, // jika dari API sudah URL lengkap
                                width: 80,
                                height: 80,
                                fit: BoxFit.cover,
                                errorBuilder:
                                    (context, error, stackTrace) => Container(
                                      width: 80,
                                      height: 80,
                                      color: Colors.grey[200],
                                      child: const Icon(
                                        Icons.person,
                                        color: Colors.grey,
                                      ),
                                    ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            // Psychologist Details
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    psikolog.name,
                                    style: GoogleFonts.kanit(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    psikolog.specialization,
                                    style: GoogleFonts.kanit(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.star,
                                            size: 16,
                                            color: Colors.amber,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            psikolog.rating.toString(),
                                            style: GoogleFonts.kanit(
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(width: 16),
                                      Text(
                                        '${psikolog.experience} tahun',
                                        style: GoogleFonts.kanit(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Rp ${psikolog.price}',
                                    style: GoogleFonts.kanit(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF0077B6),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Arrow Icon
                            const Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: Colors.grey,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 4),
    );
  }

  Widget _buildSpecialistCategory({
    required String imagePath,
    required String label,
  }) {
    return Column(
      children: [
        ClipOval(
          child: Image.asset(
            imagePath,
            width: 60,
            height: 60,
            fit: BoxFit.cover,
            errorBuilder:
                (context, error, stackTrace) => Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person, size: 30, color: Colors.grey),
                ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          label,
          style: GoogleFonts.kanit(fontSize: 14, fontWeight: FontWeight.w500),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
