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
  final bool isActive;
  final bool mustChangePassword;
  final DateTime createdAt;

  const UserProfile({
    required this.id,
    required this.fullName,
    required this.username,
    required this.role,
    this.phone,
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
      'phone': phone,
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
          isActive == other.isActive &&
          mustChangePassword == other.mustChangePassword;

  @override
  int get hashCode => Object.hash(
    id,
    fullName,
    username,
    role,
    phone,
    isActive,
    mustChangePassword,
  );

  @override
  String toString() {
    return 'UserProfile(id: $id, username: $username, role: ${role.name}, isActive: $isActive, mustChangePassword: $mustChangePassword)';
  }
}
