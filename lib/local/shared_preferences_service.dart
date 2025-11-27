import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class SharedPreferencesService {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Auth Token Management
  static Future<bool> setToken(String token) async {
    return await _prefs?.setString('token', token) ?? false;
  }

  static String? getToken() {
    return _prefs?.getString('token');
  }

  static Future<bool> removeToken() async {
    return await _prefs?.remove('token') ?? false;
  }

  // User Data Management
  static Future<bool> setUserData(Map<String, dynamic> userData) async {
    return await _prefs?.setString('user_data', jsonEncode(userData)) ?? false;
  }

  static Map<String, dynamic>? getUserData() {
    final userDataString = _prefs?.getString('user_data');
    if (userDataString != null) {
      return jsonDecode(userDataString);
    }
    return null;
  }

  static Future<bool> removeUserData() async {
    return await _prefs?.remove('user_data') ?? false;
  }

  // App Theme Settings
  static Future<bool> setDarkMode(bool isDarkMode) async {
    return await _prefs?.setBool('dark_mode', isDarkMode) ?? false;
  }

  static bool getDarkMode() {
    return _prefs?.getBool('dark_mode') ?? false;
  }

  // Last Sync Time for Offline Data
  static Future<bool> setLastSync(String key, String timestamp) async {
    return await _prefs?.setString('last_sync_$key', timestamp) ?? false;
  }

  static String? getLastSync(String key) {
    return _prefs?.getString('last_sync_$key');
  }

  // First Launch Check
  static Future<bool> setFirstLaunch(bool isFirstLaunch) async {
    return await _prefs?.setBool('first_launch', isFirstLaunch) ?? false;
  }

  static bool getFirstLaunch() {
    return _prefs?.getBool('first_launch') ?? true;
  }

  // Clear all data (for logout)
  static Future<bool> clearAll() async {
    return await _prefs?.clear() ?? false;
  }

  // Language Settings
  static Future<bool> setLanguage(String languageCode) async {
    return await _prefs?.setString('language', languageCode) ?? false;
  }

  static String getLanguage() {
    return _prefs?.getString('language') ?? 'id';
  }

  // Tambahkan method ini:
  static Future<bool> setString(String key, String value) async {
    return await _prefs?.setString(key, value) ?? false;
  }

  static String? getString(String key) {
    return _prefs?.getString(key);
  }
}