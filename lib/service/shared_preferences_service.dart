// file: lib/service/shared_preferences_service.dart
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class SharedPreferencesService {
  // ==================== KEYS ====================
  static const String _tokenKey = 'access_token';
  static const String _userDataKey = 'user_data';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _emailKey = 'email';
  static const String _nameKey = 'name';
  static const String _userIdKey = 'user_id';
  static const String _phoneKey = 'phone';
  static const String _avatarKey = 'avatar_url';
  static const String _firstLaunchKey = 'first_launch';
  static const String _darkModeKey = 'dark_mode';
  static const String _notificationsKey = 'notifications_enabled';
  static const String _languageKey = 'language';
  static const String _lastLoginKey = 'last_login';
  static const String _dobKey = 'dob';
  static const String _genderKey = 'gender';
  static const String _passwordKey = 'password';

  // ==================== SINGLETON INSTANCE ====================
  static SharedPreferences? _prefs;

  static Future<SharedPreferences> get _instance async {
    if (_prefs != null) return _prefs!;
    _prefs = await SharedPreferences.getInstance();
    return _prefs!;
  }

  // ==================== INITIALIZATION ====================
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ==================== AUTHENTICATION METHODS ====================

  // Token Management
  static Future<String?> getToken() async {
    final prefs = await _instance;
    return prefs.getString(_tokenKey);
  }

  static Future<void> setToken(String token) async {
    final prefs = await _instance;
    await prefs.setString(_tokenKey, token);
    await prefs.setBool(_isLoggedInKey, true);
  }

  static Future<void> removeToken() async {
    final prefs = await _instance;
    await prefs.remove(_tokenKey);
    await prefs.setBool(_isLoggedInKey, false);
  }

  // Login Status
  static Future<bool> isLoggedIn() async {
    final prefs = await _instance;
    return prefs.getBool(_isLoggedInKey) ?? false;
  }

  static Future<void> setLoggedIn(bool value) async {
    final prefs = await _instance;
    await prefs.setBool(_isLoggedInKey, value);
  }

  // User ID
  static Future<int?> getUserId() async {
    final prefs = await _instance;
    return prefs.getInt(_userIdKey);
  }

  static Future<void> setUserId(int userId) async {
    final prefs = await _instance;
    await prefs.setInt(_userIdKey, userId);
  }

  // ==================== USER PROFILE METHODS ====================

  // Full User Data (as JSON string)
  static Future<void> setUserData(Map<String, dynamic> userData) async {
    final prefs = await _instance;

    // Simpan data individual untuk akses cepat
    if (userData['id'] != null) {
      await prefs.setInt(_userIdKey, int.parse(userData['id'].toString()));
    }
    if (userData['email'] != null) {
      await prefs.setString(_emailKey, userData['email'].toString());
    }
    if (userData['name'] != null) {
      await prefs.setString(_nameKey, userData['name'].toString());
    }
    if (userData['phone'] != null) {
      await prefs.setString(_phoneKey, userData['phone'].toString());
    }
    if (userData['avatar_url'] != null) {
      await prefs.setString(_avatarKey, userData['avatar_url'].toString());
    }
    if (userData['created_at'] != null) {
      await prefs.setString('created_at', userData['created_at'].toString());
    }

    // Tambahan: dob & gender
    if (userData['dob'] != null) {
      await prefs.setString(_dobKey, userData['dob'].toString());
    }
    if (userData['gender'] != null) {
      await prefs.setString(_genderKey, userData['gender'].toString());
    }

    // Simpan juga sebagai JSON string lengkap (menggunakan jsonEncode)
    final userJson = _convertMapToJsonString(userData);
    await prefs.setString(_userDataKey, userJson);
  }

  static Future<Map<String, dynamic>?> getUserData() async {
    final prefs = await _instance;
    final userJson = prefs.getString(_userDataKey);

    if (userJson != null && userJson.isNotEmpty) {
      try {
        return _parseJsonStringToMap(userJson);
      } catch (e) {
        print('Error parsing user data: $e');
        return null;
      }
    }
    return null;
  }

  // Individual User Fields
  static Future<String?> getEmail() async {
    final prefs = await _instance;
    return prefs.getString(_emailKey);
  }

  static Future<void> setEmail(String email) async {
    final prefs = await _instance;
    await prefs.setString(_emailKey, email);
  }

  static Future<String?> getName() async {
    final prefs = await _instance;
    return prefs.getString(_nameKey);
  }

  static Future<void> setName(String name) async {
    final prefs = await _instance;
    await prefs.setString(_nameKey, name);
  }

  static Future<String?> getPhone() async {
    final prefs = await _instance;
    return prefs.getString(_phoneKey);
  }

  static Future<void> setPhone(String phone) async {
    final prefs = await _instance;
    await prefs.setString(_phoneKey, phone);
  }

  static Future<String?> getAvatarUrl() async {
    final prefs = await _instance;
    return prefs.getString(_avatarKey);
  }

  static Future<void> setAvatarUrl(String avatarUrl) async {
    final prefs = await _instance;
    await prefs.setString(_avatarKey, avatarUrl);
  }

  static Future<String?> getLastLogin() async {
    final prefs = await _instance;
    return prefs.getString(_lastLoginKey);
  }

  static Future<void> setLastLogin(String dateTime) async {
    final prefs = await _instance;
    await prefs.setString(_lastLoginKey, dateTime);
  }

  // Dob & Gender getters/setters
  static Future<String?> getDob() async {
    final prefs = await _instance;
    return prefs.getString(_dobKey);
  }

  static Future<void> setDob(String dob) async {
    final prefs = await _instance;
    await prefs.setString(_dobKey, dob);
  }

  static Future<String?> getGender() async {
    final prefs = await _instance;
    return prefs.getString(_genderKey);
  }

  static Future<void> setGender(String gender) async {
    final prefs = await _instance;
    await prefs.setString(_genderKey, gender);
  }

  // ==================== APP SETTINGS METHODS ====================

  // First Launch
  static Future<bool> isFirstLaunch() async {
    final prefs = await _instance;
    final isFirst = prefs.getBool(_firstLaunchKey) ?? true;
    if (isFirst) {
      await prefs.setBool(_firstLaunchKey, false);
    }
    return isFirst;
  }

  static Future<void> setFirstLaunch(bool value) async {
    final prefs = await _instance;
    await prefs.setBool(_firstLaunchKey, value);
  }

  // Dark Mode
  static Future<bool> getDarkMode() async {
    final prefs = await _instance;
    return prefs.getBool(_darkModeKey) ?? false;
  }

  static Future<void> setDarkMode(bool value) async {
    final prefs = await _instance;
    await prefs.setBool(_darkModeKey, value);
  }

  // Notifications
  static Future<bool> getNotificationsEnabled() async {
    final prefs = await _instance;
    return prefs.getBool(_notificationsKey) ?? true;
  }

  static Future<void> setNotificationsEnabled(bool value) async {
    final prefs = await _instance;
    await prefs.setBool(_notificationsKey, value);
  }

  // Language
  static Future<String> getLanguage() async {
    final prefs = await _instance;
    return prefs.getString(_languageKey) ?? 'id'; // Default Bahasa Indonesia
  }

  static Future<void> setLanguage(String languageCode) async {
    final prefs = await _instance;
    await prefs.setString(_languageKey, languageCode);
  }

  // ==================== UTILITY METHODS ====================

  // Clear all user data (logout)

  // Clear everything (full reset)
  static Future<void> clearAll() async {
    final prefs = await _instance;
    await prefs.clear();
  }

  // Check if specific key exists
  static Future<bool> containsKey(String key) async {
    final prefs = await _instance;
    return prefs.containsKey(key);
  }

  // Get all keys
  static Future<Set<String>> getAllKeys() async {
    final prefs = await _instance;
    return prefs.getKeys();
  }

  // Remove specific key
  static Future<void> remove(String key) async {
    final prefs = await _instance;
    await prefs.remove(key);
  }

  // ==================== PASSWORD (INSECURE) ====================
  // NOTE: Menyimpan password plaintext di SharedPreferences tidak aman.
  // Pertimbangkan untuk menyimpan hash atau tidak menyimpan password sama sekali.
  static Future<void> setPassword(String password) async {
    final prefs = await _instance;
    await prefs.setString(_passwordKey, password);
  }

  static Future<String?> getPassword() async {
    final prefs = await _instance;
    return prefs.getString(_passwordKey);
  }

  // ==================== PRIVATE HELPER METHODS ====================

  // Convert Map to JSON string (using jsonEncode)
  static String _convertMapToJsonString(Map<String, dynamic> map) {
    return jsonEncode(map);
  }

  // Parse JSON string to Map (using jsonDecode)
  static Map<String, dynamic> _parseJsonStringToMap(String jsonString) {
    return jsonDecode(jsonString) as Map<String, dynamic>;
  }

  // ==================== CUSTOM DATA METHODS ====================

  // Save any custom string
  static Future<void> saveString(String key, String value) async {
    final prefs = await _instance;
    await prefs.setString(key, value);
  }

  static Future<String?> getString(String key) async {
    final prefs = await _instance;
    return prefs.getString(key);
  }

  // Save any custom integer
  static Future<void> saveInt(String key, int value) async {
    final prefs = await _instance;
    await prefs.setInt(key, value);
  }

  static Future<int?> getInt(String key) async {
    final prefs = await _instance;
    return prefs.getInt(key);
  }

  // Save any custom boolean
  static Future<void> saveBool(String key, bool value) async {
    final prefs = await _instance;
    await prefs.setBool(key, value);
  }

  static Future<bool?> getBool(String key) async {
    final prefs = await _instance;
    return prefs.getBool(key);
  }

  // Save any custom double
  static Future<void> saveDouble(String key, double value) async {
    final prefs = await _instance;
    await prefs.setDouble(key, value);
  }

  static Future<double?> getDouble(String key) async {
    final prefs = await _instance;
    return prefs.getDouble(key);
  }

  // Save string list
  static Future<void> saveStringList(String key, List<String> value) async {
    final prefs = await _instance;
    await prefs.setStringList(key, value);
  }

  static Future<List<String>?> getStringList(String key) async {
    final prefs = await _instance;
    return prefs.getStringList(key);
  }
}
