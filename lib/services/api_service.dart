import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/konsultasi.dart';
import '../models/psikolog.dart';
import '../models/video.dart';
import '../models/artikel.dart';
import '../models/userProfile.dart' as user_model; // Tambahkan alias

class ApiService {
  static const String _baseUrl = "http://10.0.2.2:8000/api";

  static var baseUrl;

  // ---- AUTH ----
  static Future<Map<String, dynamic>> signUp(
    String name,
    String email,
    String password,
  ) async {
    final response = await http
        .post(
          Uri.parse("$_baseUrl/register"),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode({
            'name': name,
            'email': email,
            'password': password,
          }),
        )
        .timeout(const Duration(seconds: 10));
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    final response = await http
        .post(
          Uri.parse("$_baseUrl/login?email=$email&password=$password"),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 10));
    final result = jsonDecode(response.body);
    if (result['access_token'] != null) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', result['access_token']);
    }
    return result;
  }

  static Future<Map<String, dynamic>> forgotPassword(
    String email,
    String newPassword,
  ) async {
    final response = await http
        .post(
          Uri.parse("$_baseUrl/forgot-password"),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode({'email': email, 'password': newPassword}),
        )
        .timeout(const Duration(seconds: 10));
    return jsonDecode(response.body);
  }

  // ---- ARTIKEL ----
  static Future<List<Artikel>> fetchArtikel() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      final response = await http
          .get(
            Uri.parse('$_baseUrl/artikel'),
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 10));

      print('Artikel Response Status: ${response.statusCode}');
      print('Artikel Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        late final List<dynamic> data;
        if (decoded is List) {
          data = decoded;
        } else if (decoded is Map && decoded.containsKey('data')) {
          data = decoded['data'];
        } else {
          throw Exception('Format artikel tidak dikenali');
        }
        return data.map((json) => Artikel.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load articles: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching articles: $e');
      throw Exception('Failed to load articles');
    }
  }

  static Future<Artikel> fetchArtikelById(int id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final response = await http.get(
        Uri.parse('$_baseUrl/artikel/$id'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map && decoded.containsKey('data')) {
          return Artikel.fromJson(decoded['data']);
        }
        if (decoded is Map) {
          return Artikel.fromJson(decoded as Map<String, dynamic>);
        }
        throw Exception('Format artikel tidak dikenali');
      } else {
        throw Exception('Failed to load article: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load article: $e');
    }
  }

  // ---- PODCAST ----
  Future<List<dynamic>> fetchPodcast() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/podcast'),
      headers: {'Accept': 'application/json'},
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data is List ? data : data['data'] ?? [];
    } else {
      throw Exception('Gagal memuat podcast');
    }
  }

  Future<List<Psychologist>> fetchPsikolog() async {
    try {
      print('Starting to fetch psychologists...');

      // Get the auth token
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      if (token == null) {
        throw Exception('Not authenticated - token is null');
      }

      final response = await http
          .get(
            Uri.parse('$_baseUrl/psikolog'),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token', // Add authorization header
            },
          )
          .timeout(const Duration(seconds: 10));

      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = jsonDecode(response.body);

        if (!jsonResponse.containsKey('data')) {
          print('Response does not contain data key');
          throw Exception('Invalid response format');
        }

        final List<dynamic> psychologistsList = jsonResponse['data'];
        return psychologistsList
            .map((data) => Psychologist.fromJson(data))
            .toList();
      } else if (response.statusCode == 401) {
        print('Authentication failed - invalid or expired token');
        throw Exception('Please login again to continue');
      } else {
        print('API Error: ${response.statusCode}');
        print('Error response: ${response.body}');
        throw Exception('Failed to load psychologists: ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      print('Exception occurred: $e');
      print('Stack trace: $stackTrace');
      throw Exception('Failed to fetch psychologists: $e');
    }
  }

  // ---- KONSULTASI ----

  Future<List<Konsultasi>> getAllKonsultasi() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    final response = await http.get(
      Uri.parse('$_baseUrl/konsultasi'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body)['data'];
      return data.map((json) => Konsultasi.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load konsultasi');
    }
  }

  Future<List<Konsultasi>> getKonsultasiByClient(int clientId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    final response = await http.get(
      Uri.parse('$_baseUrl/konsultasi/$clientId'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body)['data'];
      return data.map((json) => Konsultasi.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load konsultasi by client');
    }
  }

  // ---- KONSULTASI ----
  // ---- KONSULTASI ----
  Future<Map<String, dynamic>> createKonsultasi({
    required int idPsikolog,
    required String tglKonsul,
    required String jamKonsul,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      if (token.isEmpty) {
        throw Exception('Token tidak tersedia, silakan login kembali');
      }

      final response = await http
          .post(
            Uri.parse('$_baseUrl/konsultasi'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'id_psikolog': idPsikolog,
              'tgl_konsul': tglKonsul,
              'jam_konsul': jamKonsul,
            }),
          )
          .timeout(const Duration(seconds: 10));

      print('Response Status: ${response.statusCode}');
      print('Response Body: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        return {'success': true, 'data': responseData};
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Gagal membuat konsultasi',
          'errors': responseData['errors'] ?? {},
        };
      }
    } catch (e) {
      print('Error creating konsultasi: $e');
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  Future<Konsultasi> updateKonsultasi({
    required int id,
    required String tglKonsul,
    String? jamKonsul,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    final response = await http.put(
      Uri.parse('$_baseUrl/konsultasi/$id'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: json.encode({'tgl_konsul': tglKonsul, 'jam_konsul': jamKonsul}),
    );

    if (response.statusCode == 200) {
      return Konsultasi.fromJson(json.decode(response.body)['data']);
    } else {
      throw Exception('Failed to update konsultasi');
    }
  }

  Future<void> deleteKonsultasi(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    final response = await http.delete(
      Uri.parse('$_baseUrl/konsultasi/$id'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete konsultasi');
    }
  }

  static Future<List<Video>> fetchVideos() async {
    final response = await http.get(Uri.parse('$_baseUrl/videos'));

    if (response.statusCode == 200) {
      List jsonResponse = json.decode(response.body);
      return jsonResponse.map((video) => Video.fromJson(video)).toList();
    } else {
      throw Exception('Failed to load videos');
    }
  }

  static Future<Video> fetchVideoById(int id) async {
    final response = await http.get(Uri.parse('$_baseUrl/videos/$id'));

    if (response.statusCode == 200) {
      return Video.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load video');
    }
  }

  Future<List<Konsultasi>> fetchKonsultasiByUser(
    int userId,
    String token,
  ) async {
    final response = await http.get(
      Uri.parse('http://10.0.2.2:8000/api/konsultasi/$userId'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body)['data'];
      return data.map((json) => Konsultasi.fromJson(json)).toList();
    } else {
      throw Exception('Gagal memuat riwayat konsultasi');
    }
  }

  // Method fetchUserProfile yang sudah ada di ApiService
  static Future<user_model.UserProfile> getUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    final response = await http
        .get(
          Uri.parse('$_baseUrl/user'),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      final userData = decoded['data'] ?? decoded;
      return user_model.UserProfile.fromJson(userData);
    } else {
      throw Exception('Failed to load user profile');
    }
  }

  static Future<user_model.UserProfile> updateUserProfile(
    Map<String, dynamic> userData,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      final response = await http
          .put(
            Uri.parse('$_baseUrl/user'),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(userData),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return user_model.UserProfile.fromJson(data['data'] ?? data);
      } else {
        throw Exception('Failed to update profile: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating profile: $e');
    }
  }

  Future<user_model.UserProfile> fetchUserProfile(String s) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    print('Token: $token');

    final response = await http.get(
      Uri.parse('$_baseUrl/user'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final userData = data['data'] ?? data;
      return user_model.UserProfile.fromJson(userData);
    } else {
      throw Exception('Failed to load profile: ${response.statusCode}');
    }
  }
}