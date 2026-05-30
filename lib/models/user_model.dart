enum UserRole { admin, student }

class UserModel {
  final String uid;
  final String email;
  final String name;
  final String role;
  final String? photoUrl;
  final String? phone;
  final DateTime? createdAt;
  final bool isActive;

  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    required this.role,
    this.photoUrl,
    this.phone,
    this.createdAt,
    this.isActive = true,
  });

  UserRole get userRole =>
      role == 'admin' ? UserRole.admin : UserRole.student;

  bool get isAdmin => role == 'admin';

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      role: map['role'] ?? 'student',
      photoUrl: map['photoUrl'],
      phone: map['phone'],
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString())
          : null,
      isActive: map['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'name': name,
      'role': role,
      'photoUrl': photoUrl,
      'phone': phone,
      'createdAt': createdAt?.toIso8601String(),
      'isActive': isActive,
    };
  }

  UserModel copyWith({
    String? name,
    String? photoUrl,
    String? phone,
    bool? isActive,
  }) {
    return UserModel(
      uid: uid,
      email: email,
      name: name ?? this.name,
      role: role,
      photoUrl: photoUrl ?? this.photoUrl,
      phone: phone ?? this.phone,
      createdAt: createdAt,
      isActive: isActive ?? this.isActive,
    );
  }
}
