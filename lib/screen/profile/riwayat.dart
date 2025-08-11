import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/konsultasi.dart';
import '../../services/api_service.dart';

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  late Future<List<Konsultasi>> _futureKonsultasi;

  @override
  void initState() {
    super.initState();
    _futureKonsultasi = _loadKonsultasi();
  }

  Future<List<Konsultasi>> _loadKonsultasi() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    final userId =
        prefs.getInt('user_id') ?? 0; // Pastikan user_id disimpan saat login
    return ApiService().fetchKonsultasiByUser(userId, token);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Riwayat',
          style: GoogleFonts.kanit(fontSize: 22, fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: DefaultTabController(
        length: 3,
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: const Color(0xFF7AD8FE).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                labelColor: const Color(0xFF7AD8FE),
                unselectedLabelColor: Colors.grey,
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.white,
                ),
                labelStyle: GoogleFonts.kanit(fontWeight: FontWeight.w500),
                tabs: const [
                  Tab(text: 'Tes'),
                  Tab(text: 'Konsultasi'),
                  Tab(text: 'Pembayaran'),
                ],
              ),
            ),

            const SizedBox(height: 10),
            Expanded(
              child: TabBarView(
                children: [
                  // Tab 1: Mental Health Tests
                  _buildTesKesehatan(),

                  // Tab 2: Consultations
                  _buildKonsultasi(),

                  // Tab 3: Payments
                  _buildPembayaran(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTesKesehatan() {
    final List<Map<String, dynamic>> tests = [
      {
        'title': 'Tes Depresi',
        'date': DateTime(2023, 10, 15),
        'result': 'Sedang',
        'score': '65/100',
        'color': Colors.orange,
      },
      {
        'title': 'Tes Kecemasan',
        'date': DateTime(2023, 9, 28),
        'result': 'Rendah',
        'score': '30/100',
        'color': Colors.green,
      },
      {
        'title': 'Tes Stres',
        'date': DateTime(2023, 8, 10),
        'result': 'Tinggi',
        'score': '80/100',
        'color': Colors.red,
      },
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: tests.length,
      itemBuilder: (context, index) {
        final test = tests[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: const Color(0xFF7AD8FE).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.psychology_outlined, color: test['color']),
            ),
            title: Text(
              test['title'],
              style: GoogleFonts.kanit(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  DateFormat('dd MMMM yyyy').format(test['date']),
                  style: GoogleFonts.kanit(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: test['color'].withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        test['result'],
                        style: GoogleFonts.kanit(
                          fontSize: 12,
                          color: test['color'],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      test['score'],
                      style: GoogleFonts.kanit(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: () {
              // Navigate to test detail
            },
          ),
        );
      },
    );
  }

  Widget _buildKonsultasi() {
    return FutureBuilder<List<Konsultasi>>(
      future: _futureKonsultasi,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Gagal memuat data konsultasi'));
        }
        final consultations = snapshot.data ?? [];
        if (consultations.isEmpty) {
          return Center(child: Text('Belum ada riwayat konsultasi'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: consultations.length,
          itemBuilder: (context, index) {
            final consult = consultations[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xFF7AD8FE).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.people_alt_outlined,
                    color: Color(0xFF7AD8FE),
                  ),
                ),
                title: Text(
                  consult.psikolog?['nama_lengkap'] ?? '-',
                  style: GoogleFonts.kanit(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(
                      '${consult.tglKonsul} • ${consult.jamKonsul}',
                      style: GoogleFonts.kanit(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color:
                                consult.status == 'Selesai'
                                    ? Colors.green.withOpacity(0.2)
                                    : Colors.orange.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            consult.status ?? 'Dijadwalkan',
                            style: GoogleFonts.kanit(
                              fontSize: 12,
                              color:
                                  consult.status == 'Selesai'
                                      ? Colors.green
                                      : Colors.orange,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                onTap: () {
                  // Navigate to consultation detail
                },
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPembayaran() {
    final List<Map<String, dynamic>> payments = [
      {
        'service': 'Konsultasi dengan Dr. Sarah',
        'date': DateTime(2023, 11, 5),
        'amount': 'Rp 250.000',
        'status': 'Lunas',
        'method': 'OVO',
      },
      {
        'service': 'Tes Kesehatan Mental',
        'date': DateTime(2023, 10, 15),
        'amount': 'Rp 150.000',
        'status': 'Lunas',
        'method': 'Bank Transfer',
      },
      {
        'service': 'Konsultasi dengan Dr. Budi',
        'date': DateTime(2023, 10, 22),
        'amount': 'Rp 200.000',
        'status': 'Dibatalkan',
        'method': 'Gopay',
      },
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: payments.length,
      itemBuilder: (context, index) {
        final payment = payments[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: const Color(0xFF7AD8FE).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.receipt_outlined,
                color: Color(0xFF7AD8FE),
              ),
            ),
            title: Text(
              payment['service'],
              style: GoogleFonts.kanit(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  DateFormat('dd MMMM yyyy').format(payment['date']),
                  style: GoogleFonts.kanit(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      payment['amount'],
                      style: GoogleFonts.kanit(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color:
                            payment['status'] == 'Lunas'
                                ? Colors.green.withOpacity(0.2)
                                : Colors.red.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        payment['status'],
                        style: GoogleFonts.kanit(
                          fontSize: 12,
                          color:
                              payment['status'] == 'Lunas'
                                  ? Colors.green
                                  : Colors.red,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
              ],
            ),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: () {
              // Navigate to payment detail
            },
          ),
        );
      },
    );
  }
}
