import 'package:flutter/foundation.dart';

@immutable
class UserModel {
  final String uid;
  final String email;
  final String fullName;
  final String role; // 'user' | 'admin'
  final bool disabled;
  final DateTime createdAt;
  final bool emailVerified;

  const UserModel({
    required this.uid,
    required this.email,
    required this.fullName,
    this.role = 'user',
    this.disabled = false,
    required this.createdAt,
    this.emailVerified = false,
  });

  bool get isAdmin => role == 'admin';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] as String? ?? '',
      email: json['email'] as String? ?? '',
      fullName: json['fullName'] as String? ?? 'Gym Member',
      role: json['role'] as String? ?? 'user',
      disabled: json['disabled'] as bool? ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      emailVerified: json['emailVerified'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'email': email,
        'fullName': fullName,
        'role': role,
        'disabled': disabled,
        'createdAt': createdAt.toIso8601String(),
        'emailVerified': emailVerified,
      };

  UserModel copyWith({
    String? uid,
    String? email,
    String? fullName,
    String? role,
    bool? disabled,
    DateTime? createdAt,
    bool? emailVerified,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      disabled: disabled ?? this.disabled,
      createdAt: createdAt ?? this.createdAt,
      emailVerified: emailVerified ?? this.emailVerified,
    );
  }
}
