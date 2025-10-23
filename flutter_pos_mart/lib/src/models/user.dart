import 'dart:convert';

import 'package:crypto/crypto.dart';

class AppUser {
  final int? id;
  final String username;
  final String passwordHash;
  final DateTime createdAt;

  const AppUser({
    this.id,
    required this.username,
    required this.passwordHash,
    required this.createdAt,
  });

  AppUser copyWith({
    int? id,
    String? username,
    String? passwordHash,
    DateTime? createdAt,
  }) {
    return AppUser(
      id: id ?? this.id,
      username: username ?? this.username,
      passwordHash: passwordHash ?? this.passwordHash,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'password_hash': passwordHash,
      'created_at': createdAt.toIso8601String(),
    };
  }

  static AppUser fromMap(Map<String, dynamic> map) {
    return AppUser(
      id: map['id'] as int?,
      username: map['username'] as String,
      passwordHash: map['password_hash'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  static String hashPassword({required String username, required String password}) {
    final String salted = '$username:$password';
    final List<int> bytes = utf8.encode(salted);
    return sha256.convert(bytes).toString();
  }
}
