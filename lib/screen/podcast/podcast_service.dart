import 'dart:convert';
import 'package:http/http.dart' as http;


class PodcastService {
  final String baseUrl = 'http://10.0.2.2:8000/api';

  Future<List<dynamic>> fetchPodcast() async {
    final response = await http.get(Uri.parse('$baseUrl/podcast'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Gagal memuat artikel');
    }
  }
}