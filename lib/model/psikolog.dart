import 'package:intl/intl.dart';

class Psychologist {
  final int id;
  final int? userId; // bisa null untuk dummy data
  final String name;
  final String imagePath;
  final String specialization;
  final int experience; // tahun sebagai integer
  final List<String> tags;
  final double rating;
  final int price;
  final Map<String, String>? schedule; // optional

  Psychologist({
    required this.id,
    this.userId,
    required this.name,
    required this.imagePath,
    required this.specialization,
    required this.experience,
    required this.tags,
    required this.rating,
    required this.price,
    this.schedule,
  });

  factory Psychologist.fromJson(Map<String, dynamic> json) {
    double parseRating(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    int parseExperience(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      if (value is double) return value.toInt();
      return 0;
    }

    Map<String, String>? parseSchedule(dynamic value) {
      if (value == null) return null;
      if (value is Map) {
        return value.map((k, v) => MapEntry(k.toString(), v.toString()));
      }
      return null;
    }

    return Psychologist(
      id:
          (json['id'] ?? 0) is int
              ? json['id'] as int
              : int.tryParse((json['id'] ?? '0').toString()) ?? 0,
      userId:
          json['user_id'] != null
              ? ((json['user_id'] is int)
                  ? json['user_id'] as int
                  : int.tryParse(json['user_id'].toString()))
              : null,
      name: (json['nama_lengkap'] ?? json['name'] ?? '').toString(),
      imagePath: (json['foto'] ?? json['imagePath'] ?? '').toString(),
      specialization:
          (json['spesialis'] ?? json['specialization'] ?? '').toString(),
      experience: parseExperience(
        json['pengalaman_tahun'] ?? json['experience'],
      ),
      tags: json['tags'] != null ? List<String>.from(json['tags']) : <String>[],
      rating: parseRating(json['penilaian'] ?? json['rating']),
      price:
          (json['biaya_konsultasi'] ?? json['price'] ?? 0) is int
              ? (json['biaya_konsultasi'] ?? json['price'] ?? 0) as int
              : int.tryParse(
                    (json['biaya_konsultasi'] ?? json['price'] ?? '0')
                        .toString(),
                  ) ??
                  0,
      schedule: parseSchedule(json['schedule'] ?? json['jadwal']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'imagePath': imagePath,
      'specialization': specialization,
      'experience': experience,
      'tags': tags,
      'rating': rating,
      'price': price,
      'schedule': schedule,
    };
  }
}
