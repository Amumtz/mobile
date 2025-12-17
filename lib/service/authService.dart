// file: services/local_auth_service.dart
import '../database/databaseHelper.dart';

class LocalAuthService {
  static final DatabaseHelper _dbHelper = DatabaseHelper();

  // Sign Up (Registrasi)
  static Future<Map<String, dynamic>> signUp({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? dob,
    String? gender,
  }) async {
    return await _dbHelper.registerUser(
      email: email,
      name: name,
      password: password,
      phone: phone,
      dob: dob,
      gender: gender,
    );
  }

  // Login
  static Future<Map<String, dynamic>?> login({
    required String email,
    required String password,
    String? deviceInfo,
  }) async {
    try {
      return await _dbHelper.loginUser(
        email: email,
        password: password,
        deviceInfo: deviceInfo,
      );
    } catch (e) {
      print('Login error: $e');
      return null;
    }
  }

  // Forgot Password (Reset)
  static Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    try {
      final result = await _dbHelper.resetPassword(
        email: email,
        newPassword: newPassword,
      );
      return result;
    } catch (e) {
      return {'success': false, 'message': 'Gagal reset password: $e'};
    }
  }

  // Update Profile
  static Future<Map<String, dynamic>> updateProfile({
    required int userId,
    String? name,
    String? phone,
    String? dob,
    String? gender,
    String? avatarUrl,
  }) async {
    try {
      final result = await _dbHelper.updateProfile(
        userId: userId,
        name: name,
        phone: phone,
        dob: dob,
        gender: gender,
        avatarUrl: avatarUrl,
      );
      return result;
    } catch (e) {
      return {'success': false, 'message': 'Gagal update profil: $e'};
    }
  }

  // Change Password
  static Future<Map<String, dynamic>> changePassword({
    required String email,
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      final result = await _dbHelper.changePassword(
        email: email,
        oldPassword: oldPassword,
        newPassword: newPassword,
      );
      return result;
    } catch (e) {
      return {'success': false, 'message': 'Gagal ganti password: $e'};
    }
  }

  // Validate Token
  static Future<Map<String, dynamic>?> validateToken(String token) async {
    return await _dbHelper.validateSession(token);
  }

  // Logout
  static Future<void> logout(String token) async {
    await _dbHelper.logout(token);
  }

  // Check if user exists
  static Future<bool> userExists(String email) async {
    final user = await _dbHelper.getUserByEmail(email);
    return user != null;
  }

  // Get user by email
  static Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    return await _dbHelper.getUserByEmail(email);
  }

  // Get user by ID
  static Future<Map<String, dynamic>?> getUserById(int id) async {
    return await _dbHelper.getUserById(id);
  }

  static forgotPassword({required String email, required String newPassword}) {}
}
