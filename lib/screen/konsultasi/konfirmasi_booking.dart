import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../service/shared_preferences_service.dart';
import '../../database/databaseHelper.dart';
import '../../model/psikolog.dart';
import 'pembayaran_berhasil.dart';

class KonfirmasiBooking extends StatefulWidget {
  final Psychologist psychologist;
  final DateTime date;
  final TimeOfDay time;
  final int duration;

  const KonfirmasiBooking({
    required this.psychologist,
    required this.date,
    required this.time,
    required this.duration,
    Key? key,
  }) : super(key: key);

  @override
  State<KonfirmasiBooking> createState() => _KonfirmasiBookingState();
}

class _KonfirmasiBookingState extends State<KonfirmasiBooking> {
  String selectedMethod = 'Bank Transfer';
  String? selectedBank;
  bool _isProcessing = false;

  final List<Map<String, String>> banks = [
    {'name': 'Mandiri', 'icon': 'assets/images/mandiri.png'},
    {'name': 'BRI', 'icon': 'assets/images/bri.png'},
    {'name': 'BCA', 'icon': 'assets/images/bca.png'},
    {'name': 'BNI', 'icon': 'assets/images/bni.png'},
    {'name': 'BSI', 'icon': 'assets/images/bsi.png'},
  ];

  Future<void> _saveKonsultasi() async {
    setState(() {
      _isProcessing = true;
    });

    try {
      final dbHelper = DatabaseHelper(); // singleton factory
      final userId = await SharedPreferencesService.getUserId() ?? 0;

      final waktu =
          '${widget.time.hour.toString().padLeft(2, '0')}:${widget.time.minute.toString().padLeft(2, '0')}';

      final totalHarga =
          widget.duration == 30
              ? widget.psychologist.price ~/ 2
              : widget.psychologist.price;

      // Insert konsultasi (mapped to canonical 'consultations' table via db helper)
      final konsultasiId = await dbHelper.insertKonsultasi({
        'user_id': userId,
        'nama_psikolog': widget.psychologist.name,
        'spesialisasi': widget.psychologist.specialization,
        'tanggal': DateFormat('yyyy-MM-dd').format(widget.date),
        'waktu': waktu,
        'durasi': widget.duration,
        'total_harga': totalHarga,
        'metode': 'Video Call',
        'status': 'Menunggu Pembayaran',
        'created_at': DateTime.now().toIso8601String(),
      });

      if (konsultasiId > 0) {
        // Insert payment into canonical 'payments' table
        await dbHelper.insertPembayaran({
          'user_id': userId,
          'service': 'Konsultasi dengan ${widget.psychologist.name}',
          'tanggal_pembayaran': DateTime.now().toIso8601String(),
          'total_bayar': totalHarga,
          'status': 'Lunas',
          'metode_pembayaran': selectedMethod,
        });

        // Add notification (stored as JSON string list under 'notifications')
        final now = DateTime.now().toIso8601String();
        final notifMap = {
          'title': 'Pembayaran Berhasil',
          'desc':
              'Pembayaran untuk konsultasi dengan ${widget.psychologist.name} sebesar Rp $totalHarga telah berhasil.',
          'time': now,
        };

        final existing =
            await SharedPreferencesService.getStringList('notifications') ?? [];
        existing.insert(0, jsonEncode(notifMap));
        await SharedPreferencesService.saveStringList(
          'notifications',
          existing,
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const PembayaranBerhasil()),
        );
      } else {
        throw Exception('Gagal menyimpan konsultasi');
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal memproses konsultasi: $e')));
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalHarga =
        widget.duration == 30
            ? widget.psychologist.price ~/ 2
            : widget.psychologist.price;
    final formattedDate = DateFormat(
      'EEEE, d MMMM y',
      'id_ID',
    ).format(widget.date);
    final formattedTime =
        widget.time.hour.toString().padLeft(2, '0') +
        ':' +
        widget.time.minute.toString().padLeft(2, '0');

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Konfirmasi Booking',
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
            Text(
              'Ringkasan Booking',
              style: GoogleFonts.kanit(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            Container(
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
              child: Column(
                children: [
                  // Info psikolog & ringkasan (sama seperti sebelumnya)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.grey[200],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            widget.psychologist.imagePath,
                            fit: BoxFit.cover,
                            errorBuilder:
                                (context, error, stackTrace) => const Icon(
                                  Icons.person,
                                  size: 40,
                                  color: Colors.grey,
                                ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    widget.psychologist.name,
                                    style: GoogleFonts.kanit(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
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
                                        size: 14,
                                      ),
                                      const SizedBox(width: 2),
                                      Text(
                                        widget.psychologist.rating.toString(),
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
                            const SizedBox(height: 2),
                            Text(
                              widget.psychologist.specialization,
                              style: GoogleFonts.kanit(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),
                  _buildDetailRow('Tanggal', formattedDate),
                  const SizedBox(height: 8),
                  _buildDetailRow('Waktu', formattedTime),
                  const SizedBox(height: 8),
                  _buildDetailRow('Durasi', '${widget.duration} menit'),
                  const SizedBox(height: 8),
                  _buildDetailRow('Metode', 'Video Call'),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Pembayaran',
                        style: GoogleFonts.kanit(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Rp $totalHarga',
                        style: GoogleFonts.kanit(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF0077B6),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            // Metode Pembayaran
            Text(
              'Metode Pembayaran',
              style: GoogleFonts.kanit(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            Container(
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
              child: Column(
                children: [
                  _buildPaymentMethod(
                    'Bank Transfer',
                    'assets/images/bank_transfer.png',
                    selectedMethod == 'Bank Transfer',
                    onTap: () {
                      setState(() {
                        selectedMethod = 'Bank Transfer';
                        selectedBank = null;
                      });
                    },
                  ),
                  if (selectedMethod == 'Bank Transfer') ...[
                    const SizedBox(height: 8),
                    Column(
                      children:
                          banks.map((bank) {
                            return ListTile(
                              leading: Image.asset(
                                bank['icon']!,
                                width: 32,
                                height: 32,
                                errorBuilder:
                                    (context, error, stackTrace) =>
                                        const Icon(Icons.account_balance),
                              ),
                              title: Text(
                                bank['name']!,
                                style: GoogleFonts.kanit(fontSize: 14),
                              ),
                              trailing: Radio<String>(
                                value: bank['name']!,
                                groupValue: selectedBank,
                                onChanged: (value) {
                                  setState(() {
                                    selectedBank = value;
                                  });
                                },
                                activeColor: const Color(0xFF0077B6),
                              ),
                              onTap: () {
                                setState(() {
                                  selectedBank = bank['name'];
                                });
                              },
                            );
                          }).toList(),
                    ),
                  ],
                  const Divider(),
                  _buildPaymentMethod(
                    'E-Wallet',
                    'assets/images/ewallet.png',
                    selectedMethod == 'E-Wallet',
                    onTap: () {
                      setState(() {
                        selectedMethod = 'E-Wallet';
                        selectedBank = null;
                      });
                    },
                  ),
                  const Divider(),
                  _buildPaymentMethod(
                    'Kartu Kredit',
                    'assets/images/credit_card.png',
                    selectedMethod == 'Kartu Kredit',
                    onTap: () {
                      setState(() {
                        selectedMethod = 'Kartu Kredit';
                        selectedBank = null;
                      });
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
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
        child: ElevatedButton(
          onPressed: _isProcessing ? null : _saveKonsultasi,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0077B6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child:
              _isProcessing
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(
                    'Bayar Sekarang',
                    style: GoogleFonts.kanit(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.kanit(fontSize: 14, color: Colors.grey[600]),
        ),
        Text(
          value,
          style: GoogleFonts.kanit(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildPaymentMethod(
    String name,
    String iconPath,
    bool isSelected, {
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: GestureDetector(
        onTap: onTap,
        child: Row(
          children: [
            Image.asset(
              iconPath,
              width: 40,
              height: 40,
              errorBuilder:
                  (context, error, stackTrace) =>
                      const Icon(Icons.payment, size: 40),
            ),
            const SizedBox(width: 12),
            Text(
              name,
              style: GoogleFonts.kanit(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? const Color(0xFF0077B6) : Colors.grey,
                  width: 2,
                ),
              ),
              child:
                  isSelected
                      ? Center(
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFF0077B6),
                          ),
                        ),
                      )
                      : null,
            ),
          ],
        ),
      ),
    );
  }
}
