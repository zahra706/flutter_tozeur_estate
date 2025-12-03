// lib/models/user.dart
class User {
  final int id;
  final String email;
  final String fullName;
  final String? phone;
  final String? profilePicture;
  final bool isActive;
  final DateTime createdAt;

  User({
    required this.id,
    required this.email,
    required this.fullName,
    this.phone,
    this.profilePicture,
    required this.isActive,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      fullName: json['full_name'],
      phone: json['phone'],
      profilePicture: json['profile_picture'],
      isActive: json['is_active'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'phone': phone,
      'profile_picture': profilePicture,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }

   User copyWith({
    String? profilePicture,
    String? fullName,
    String? phone,
  }) {
    return User(
      id: id,
      email: email,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      profilePicture: profilePicture ?? this.profilePicture,
      isActive: isActive,
      createdAt: createdAt,
    );
  }

}