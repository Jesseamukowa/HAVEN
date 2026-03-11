import 'package:flutter/material.dart';

enum UserRole { student, counsellor }

enum UserStatus { online, offline, busy, away }

class UserModel {
  final String uid; // This maps to the UUID 'id' in your database
  final String email;
  final String fullName;
  final UserRole role;
  final String? profileImageUrl;
  final String collegeName;
  final String? department;
  final String? specialization;
  final String? bio;
  final String? phone;
  final UserStatus status;
  final DateTime createdAt;
  final DateTime lastSeen;
  final List<String>? expertise;
  final bool isVerified;
  final int? yearOfStudy;

  UserModel({
    required this.uid,
    required this.email,
    required this.fullName,
    required this.role,
    this.profileImageUrl,
    required this.collegeName,
    this.department,
    this.specialization,
    this.bio,
    this.phone,
    this.status = UserStatus.offline,
    required this.createdAt,
    required this.lastSeen,
    this.expertise,
    this.isVerified = false,
    this.yearOfStudy,
  });

  factory UserModel.empty() {
    return UserModel(
      uid: '',
      email: '',
      fullName: '',
      role: UserRole.student,
      collegeName: '',
      createdAt: DateTime.now(),
      lastSeen: DateTime.now(),
      status: UserStatus.offline,
    );
  }

  // Convert to Map for sending to FastAPI
  Map<String, dynamic> toMap() {
    return {
      'id': uid, // Backend expects 'id'
      'email': email,
      'full_name': fullName,
      'role': role.name,
      'profile_image_url': profileImageUrl,
      'college_name': collegeName,
      'department': department,
      'specialization': specialization,
      'bio': bio,
      'phone': phone,
      'status': status.name,
      'created_at': createdAt.toIso8601String(),
      'last_seen': lastSeen.toIso8601String(),
      'expertise': expertise,
      'is_verified': isVerified,
      'year_of_study': yearOfStudy,
    };
  }

  // Create from Map (Receiving from FastAPI)
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      // CRITICAL: FastAPI returns the UUID as 'id'
      uid: (map['id'] ?? map['uid'] ?? '').toString(),
      email: map['email'] ?? '',
      fullName: map['full_name'] ?? map['fullName'] ?? '',
      role: UserRole.values.firstWhere(
            (e) => e.name == map['role'],
        orElse: () => UserRole.student,
      ),
      profileImageUrl: map['profile_image_url'] ?? map['profileImageUrl'],
      collegeName: map['college_name'] ?? map['collegeName'] ?? '',
      department: map['department'],
      specialization: map['specialization'],
      bio: map['bio'],
      phone: map['phone'],
      status: UserStatus.values.firstWhere(
            (e) => e.name == (map['status'] ?? 'offline'),
        orElse: () => UserStatus.offline,
      ),
      createdAt: _parseDateTime(map['created_at'] ?? map['createdAt']),
      lastSeen: _parseDateTime(map['last_seen'] ?? map['lastSeen']),
      expertise: map['expertise'] != null ? List<String>.from(map['expertise']) : null,
      isVerified: map['is_verified'] ?? map['isVerified'] ?? false,
      yearOfStudy: map['year_of_study'] ?? map['yearOfStudy'],
    );
  }

  static DateTime _parseDateTime(dynamic value) {
    if (value is String) {
      return DateTime.tryParse(value) ?? DateTime.now();
    } else if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    } else {
      return DateTime.now();
    }
  }

  UserModel copyWith({
    String? uid,
    String? email,
    String? fullName,
    UserRole? role,
    String? profileImageUrl,
    String? collegeName,
    String? department,
    String? specialization,
    String? bio,
    String? phone,
    UserStatus? status,
    DateTime? createdAt,
    DateTime? lastSeen,
    List<String>? expertise,
    bool? isVerified,
    int? yearOfStudy,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      collegeName: collegeName ?? this.collegeName,
      department: department ?? this.department,
      specialization: specialization ?? this.specialization,
      bio: bio ?? this.bio,
      phone: phone ?? this.phone,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      lastSeen: lastSeen ?? this.lastSeen,
      expertise: expertise ?? this.expertise,
      isVerified: isVerified ?? this.isVerified,
      yearOfStudy: yearOfStudy ?? this.yearOfStudy,
    );
  }

  bool get isStudent => role == UserRole.student;
  bool get isCounsellor => role == UserRole.counsellor;
}