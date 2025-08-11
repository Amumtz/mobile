import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:harmonease/models/psikolog.dart';
import 'package:harmonease/services/api_service.dart';
import '../konsultasi/konfirmasi_booking.dart';

class BookingJadwal extends StatefulWidget {
  final Psychologist psychologist;

  const BookingJadwal({super.key, required this.psychologist});

  @override
  State<BookingJadwal> createState() => _BookingJadwalState();
}

class _BookingJadwalState extends State<BookingJadwal> {
  final ApiService _apiService = ApiService();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  int _selectedDuration = 30; // default 30 menit
  bool _isLoading = false;

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Buat Janji Konsultasi', style: GoogleFonts.kanit()),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Psikolog: ${widget.psychologist.name}',
              style: GoogleFonts.kanit(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Pilih Tanggal Konsultasi',
              style: GoogleFonts.kanit(fontSize: 16),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => _selectDate(context),
              child: Text(
                _selectedDate == null
                    ? 'Pilih Tanggal'
                    : DateFormat(
                      'EEEE, d MMMM y',
                      'id_ID',
                    ).format(_selectedDate!),
                style: GoogleFonts.kanit(),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Pilih Waktu Konsultasi',
              style: GoogleFonts.kanit(fontSize: 16),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => _selectTime(context),
              child: Text(
                _selectedTime == null
                    ? 'Pilih Waktu'
                    : _selectedTime!.format(context),
                style: GoogleFonts.kanit(),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Pilih Durasi Konsultasi',
              style: GoogleFonts.kanit(fontSize: 16),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                ChoiceChip(
                  label: Text('30 Menit', style: GoogleFonts.kanit()),
                  selected: _selectedDuration == 30,
                  onSelected: (selected) {
                    setState(() {
                      _selectedDuration = 30;
                    });
                  },
                ),
                const SizedBox(width: 12),
                ChoiceChip(
                  label: Text('60 Menit', style: GoogleFonts.kanit()),
                  selected: _selectedDuration == 60,
                  onSelected: (selected) {
                    setState(() {
                      _selectedDuration = 60;
                    });
                  },
                ),
              ],
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitBooking,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: const Color(0xFF7AD8FE),
                ),
                child:
                    _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                          'Buat Janji',
                          style: GoogleFonts.kanit(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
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

  Future<void> _submitBooking() async {
    if (_selectedDate == null || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harap pilih tanggal dan waktu')),
      );
      return;
    }

    // Navigasi ke halaman konfirmasi booking, kirim data yang dibutuhkan
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => KonfirmasiBooking(
              psychologist: widget.psychologist,
              date: _selectedDate!,
              time: _selectedTime!,
              duration: _selectedDuration, // kirim durasi ke konfirmasi booking
            ),
      ),
    );
  }
}
