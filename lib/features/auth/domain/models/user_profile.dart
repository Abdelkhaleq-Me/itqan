import 'package:flutter/foundation.dart';
import 'package:itqan/features/auth/domain/models/user_role.dart';

/// Pure domain representation of a user's record from `profiles` table.
@immutable
class UserProfile {
  final String id;
  final String fullName;
  final String username;
  final UserRole role;
  final String? phone;
  final String? avatarUrl;
  final String? bio;
  final String? whatsapp;
  final bool isActive;
  final bool mustChangePassword;
  final DateTime createdAt;

  const UserProfile({
    required this.id,
    required this.fullName,
    required this.username,
    required this.role,
    this.phone,
    this.avatarUrl,
    this.bio,
    this.whatsapp,
    required this.isActive,
    required this.mustChangePassword,
    required this.createdAt,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      fullName: json['full_name'] as String? ?? '',
      username: json['username'] as String? ?? '',
      role: UserRole.fromString(json['role'] as String?),
      phone: json['phone'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      bio: json['bio'] as String?,
      whatsapp: json['whatsapp'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      mustChangePassword: json['must_change_password'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'username': username,
      'role': role.toJson(),
      if (phone != null) 'phone': phone,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      if (bio != null) 'bio': bio,
      if (whatsapp != null) 'whatsapp': whatsapp,
      'is_active': isActive,
      'must_change_password': mustChangePassword,
      'created_at': createdAt.toIso8601String(),
    };
  }

  UserProfile copyWith({
    String? id,
    String? fullName,
    String? username,
    UserRole? role,
    String? phone,
    String? avatarUrl,
    String? bio,
    String? whatsapp,
    bool? isActive,
    bool? mustChangePassword,
    DateTime? createdAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      username: username ?? this.username,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      whatsapp: whatsapp ?? this.whatsapp,
      isActive: isActive ?? this.isActive,
      mustChangePassword: mustChangePassword ?? this.mustChangePassword,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfile &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          fullName == other.fullName &&
          username == other.username &&
          role == other.role &&
          phone == other.phone &&
          avatarUrl == other.avatarUrl &&
          bio == other.bio &&
          whatsapp == other.whatsapp &&
          isActive == other.isActive &&
          mustChangePassword == other.mustChangePassword;

  @override
  int get hashCode => Object.hash(
    id,
    fullName,
    username,
    role,
    phone,
    avatarUrl,
    bio,
    whatsapp,
    isActive,
    mustChangePassword,
  );

  @override
  String toString() {
    return 'UserProfile(id: $id, username: $username, role: ${role.name}, isActive: $isActive, mustChangePassword: $mustChangePassword)';
  }
}
