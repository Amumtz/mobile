import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../service/shared_preferences_service.dart';

class UpdatePasswordScreen extends StatefulWidget {
  const UpdatePasswordScreen({super.key});

  @override
  _UpdatePasswordScreenState createState() => _UpdatePasswordScreenState();
}

class _UpdatePasswordScreenState extends State<UpdatePasswordScreen> {
  final TextEditingController currentPasswordController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  String message = '';
  Color messageColor = Colors.red;
  late final String? correctPassword;

  @override
  void initState() {
    super.initState();
    loadPassword();
  }

  Future<void> loadPassword() async {
    correctPassword = await SharedPreferencesService.getPassword();
  }

  void handleChangePassword() {
    String current = currentPasswordController.text;
    String newPass = newPasswordController.text;
    String confirm = confirmPasswordController.text;

    setState(() {
      if (current != correctPassword) {
        message = 'Password salah';
        messageColor = Colors.red;
      } else if (newPass.length < 8) {
        message = 'Password baru harus minimal 8 karakter';
        messageColor = Colors.red;
      } else if (newPass != confirm) {
        message = 'Password tidak sama dengan yang di atas';
        messageColor = Colors.red;
      } else {
        message = 'Kata sandi berhasil di ganti';
        messageColor = Colors.green;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Ubah Password',
          style: GoogleFonts.kanit(
            fontSize: 22,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Masukkan password Anda saat ini dan buat password baru',
              style: GoogleFonts.kanit(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 30),
            
            // Current Password
            _buildPasswordField(
              label: 'Password Saat Ini',
              controller: currentPasswordController,
            ),
            const SizedBox(height: 20),
            
            // New Password
            _buildPasswordField(
              label: 'Password Baru',
              controller: newPasswordController,
              hintText: 'Minimal 8 karakter',
            ),
            const SizedBox(height: 20),
            
            // Confirm Password
            _buildPasswordField(
              label: 'Konfirmasi Password Baru',
              controller: confirmPasswordController,
              hintText: 'Ketik ulang password baru',
            ),
            const SizedBox(height: 10),
            
            // Message
            if (message.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  message,
                  style: GoogleFonts.kanit(
                    color: messageColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            const SizedBox(height: 30),
            
            // Submit Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: handleChangePassword,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7AD8FE),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
                child: Text(
                  'Simpan Perubahan',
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

  Widget _buildPasswordField({
    required String label,
    required TextEditingController controller,
    String? hintText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.kanit(
            fontSize: 14,
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: TextField(
            controller: controller,
            obscureText: true,
            style: GoogleFonts.kanit(
              fontSize: 16,
              color: Colors.black,
            ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: GoogleFonts.kanit(
                fontSize: 14,
                color: Colors.grey[400],
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFF7AD8FE),
                  width: 1.5,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}