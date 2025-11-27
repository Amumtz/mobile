import 'package:flutter/material.dart';
import '../local/shared_preferences_service.dart';

class ThemeProvider with ChangeNotifier {
  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;

  ThemeProvider() {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    _isDarkMode = SharedPreferencesService.getDarkMode();
    notifyListeners();
  }

  Future<void> toggleTheme(bool isDark) async {
    _isDarkMode = isDark;
    await SharedPreferencesService.setDarkMode(isDark);
    notifyListeners();
  }
}