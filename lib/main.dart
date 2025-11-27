import 'package:flutter/material.dart';
import 'package:harmonease/screen/beranda/beranda_screen.dart';
import 'package:harmonease/screen/auth/login_screen.dart';
import 'package:harmonease/screen/auth/signup_screen.dart';
import 'package:harmonease/screen/artikel/artikelHome.dart';
import 'package:harmonease/screen/artikel/artikelView.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:harmonease/local/shared_preferences_service.dart';
import 'package:harmonease/local/db_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  await SharedPreferencesService.init();
  await DatabaseHelper().database;
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Future<String> _getInitialRoute() async {
    final token = SharedPreferencesService.getToken();
    if (token == null || token.isEmpty) {
      return '/login';
    } else {
      return '/home';
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _getInitialRoute(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return MaterialApp(
            home: Scaffold(body: Center(child: CircularProgressIndicator())),
          );
        }

        return MaterialApp(
          title: 'HarmonEase',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            primarySwatch: Colors.blue,
            fontFamily: GoogleFonts.kanit().fontFamily,
            useMaterial3: true,
          ),
          initialRoute: snapshot.data ?? '/login',
          routes: {
            '/login': (context) => const LoginScreen(),
            '/signup': (context) => const SignUpPage(),
            '/home': (context) => const Beranda(),
            '/artikel': (context) => ArtikelPage(),
          },
          onGenerateRoute: (settings) {
            if (settings.name == '/artikelView') {
              final args = settings.arguments as Map<String, dynamic>?;
              final artikelId = args?['artikelId'] as int? ?? 0;

              if (artikelId == 0) {
                return MaterialPageRoute(
                  builder: (context) => ArtikelPage(),
                );
              }

              return MaterialPageRoute(
                builder: (context) => ArtikelView(artikelId: artikelId),
              );
            }
            return null;
          },
        );
      },
    );
  }
}
