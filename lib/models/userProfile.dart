class UserProfile {
  final int id;
  final String name;
  final String email;
  final String? profilePhotoPath;
  final String? phoneNumber;
  final String? dateOfBirth;
  final String? gender;
  final String? role;

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    this.profilePhotoPath,
    this.phoneNumber,
    this.dateOfBirth,
    this.gender,
    this.role,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      profilePhotoPath: json['profile_photo_path'],
      phoneNumber: json['phone_number'],
      dateOfBirth: json['date_of_birth'],
      gender: json['gender'],
      role: json['role'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'phone_number': phoneNumber,
      'date_of_birth': dateOfBirth,
      'gender': gender,
    };
  }
}