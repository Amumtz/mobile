import 'package:flutter/material.dart';
import 'screen/beranda/beranda_screen.dart';
import 'screen/auth/login_screen.dart';
import 'screen/auth/signup_screen.dart';
import 'screen/artikel/artikelHome.dart';
import 'screen/artikel/artikelView.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'service/shared_preferences_service.dart';
import 'database/databaseHelper.dart';
import 'service/artikelService.dart';
import 'service/authService.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize services
  await initializeDateFormatting('id_ID', null);
  await SharedPreferencesService.init();
  
  // Initialize database
  final dbHelper = DatabaseHelper();
  await dbHelper.database;
  
  // Seed default articles
  await LocalArtikelService.seedDefaultArticles();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Future<String> _getInitialRoute() async {
    final token = await SharedPreferencesService.getToken();
    final isLoggedIn = await SharedPreferencesService.isLoggedIn();
    
    // Check if both token exists and user is marked as logged in
    if (token == null || token.isEmpty || !isLoggedIn) {
      return '/login';
    } else {
      // Validate token with database
      final session = await LocalAuthService.validateToken(token);
      if (session == null) {

        return '/login';
      }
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
            home: Scaffold(
              body: Center(
                child: CircularProgressIndicator(
                  color: Color(0xFF7AD8FE),
                ),
              ),
            ),
          );
        }

        return MaterialApp(
          title: 'HarmonEase',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            primaryColor: const Color(0xFF7AD8FE),
            colorScheme: ColorScheme.fromSwatch(
              primarySwatch: Colors.blue,
            ).copyWith(
              secondary: const Color(0xFF7AC3FF),
            ),
            fontFamily: GoogleFonts.kanit().fontFamily,
            useMaterial3: true,
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.white,
              elevation: 0,
              iconTheme: IconThemeData(color: Colors.black),
              titleTextStyle: TextStyle(
                color: Colors.black,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          routes: {
            '/login': (context) => const LoginScreen(),
            '/signup': (context) => const SignUpPage(),
            '/home': (context) => const Beranda(),
            '/artikel': (context) => const ArtikelPage(),
            '/artikel-view': (context) {
              // Handle artikel view with parameters
              final args = ModalRoute.of(context)?.settings.arguments;
              if (args is Map<String, dynamic>) {
                final artikelId = args['artikelId'] as int?;
                if (artikelId != null) {
                  return ArtikelView(artikelId: artikelId);
                }
              }
              // Fallback to artikel list
              return const ArtikelPage();
            },
          },
          onGenerateRoute: (settings) {
            // Handle dynamic routes
            switch (settings.name) {
              case '/artikelView':
                final args = settings.arguments as Map<String, dynamic>?;
                final artikelId = args?['artikelId'] as int? ?? 0;
                
                if (artikelId > 0) {
                  return MaterialPageRoute(
                    builder: (context) => ArtikelView(artikelId: artikelId),
                  );
                }
                // Fallback to artikel list
                return MaterialPageRoute(
                  builder: (context) => const ArtikelPage(),
                );
                
              default:
                return null;
            }
          },
          home: snapshot.data == '/home'
              ? const Beranda()
              : const LoginScreen(),
        );
      },
    );
  }
}