import 'package:flutter/material.dart';
import 'package:harmonease/screen/beranda/beranda_screen.dart';
import 'package:harmonease/screen/auth/login_screen.dart';
import 'package:harmonease/screen/auth/signup_screen.dart';
import 'package:harmonease/screen/artikel/artikelHome.dart'; // Pastikan file ini ada
import 'package:harmonease/screen/artikel/artikelView.dart'; // Pastikan file ini ada
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi Saya',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: GoogleFonts.kanit().fontFamily,
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/signup':
            (context) =>
                const SignUpPage(), // Tambahkan route lain sesuai kebutuhan
        '/home': (context) => const Beranda(),
        '/artikel': (context) => ArtikelPage(),
        '/artikelView': (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments
                  as Map<String, dynamic>;
          return ArtikelView(artikelId: args['artikelId']);
        },
      },
    );
  }
}