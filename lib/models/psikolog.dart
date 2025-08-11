class Psychologist {
  final int id;
  final int userId;
  final String name;
  final String imagePath;
  final String specialization;
  final String experience;
  final List<String> tags;
  final double rating;
  final int price;

  Psychologist({
    required this.id,
    required this.userId,
    required this.name,
    required this.imagePath,
    required this.specialization,
    required this.experience,
    required this.tags,
    required this.rating,
    required this.price,
  });

  factory Psychologist.fromJson(Map<String, dynamic> json) {
    // Parse rating value properly
    double parseRating(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    return Psychologist(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      name: json['nama_lengkap'] ?? '',
      imagePath: json['foto'] ?? '',
      specialization: json['spesialis'] ?? '',
      experience: '${json['pengalaman_tahun'] ?? 0}',
      tags: json['tags'] != null ? List<String>.from(json['tags']) : [],
      rating: parseRating(json['penilaian']),
      price: json['biaya_konsultasi'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'nama_lengkap': name,
      'foto': imagePath,
      'spesialis': specialization,
      'pengalaman_tahun': experience,
      'tags': tags,
      'penilaian': rating,
      'biaya_konsultasi': price,
    };
  }
}