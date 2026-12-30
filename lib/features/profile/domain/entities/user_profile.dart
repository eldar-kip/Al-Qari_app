import 'package:al_qari_mobile/features/auth/domain/entities/auth_session.dart';

/// Pure domain entity representing a user's profile.
final class UserProfile {
  const UserProfile({
    required this.id,
    required this.username,
    required this.createdAt,
    required this.role,
    required this.isBanned,
    this.email,
    this.avatarUrl,
  });

  final String id;
  final String? email;
  final String username;
  final DateTime createdAt;
  final String? avatarUrl;
  final UserRole role;
  final bool isBanned;

  String get avatarInitial {
    final source = username.trim().isNotEmpty
        ? username.trim()
        : (email?.trim().isNotEmpty ?? false)
        ? email!.trim()
        : 'U';
    return source[0].toUpperCase();
  }

  UserProfile copyWith({
    String? id,
    String? email,
    String? username,
    DateTime? createdAt,
    String? avatarUrl,
    UserRole? role,
    bool? isBanned,
  }) {
    return UserProfile(
      id: id ?? this.id,
      email: email ?? this.email,
      username: username ?? this.username,
      createdAt: createdAt ?? this.createdAt,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      role: role ?? this.role,
      isBanned: isBanned ?? this.isBanned,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is UserProfile &&
            other.id == id &&
            other.email == email &&
            other.username == username &&
            other.createdAt == createdAt &&
            other.avatarUrl == avatarUrl &&
            other.role == role &&
            other.isBanned == isBanned);
  }

  @override
  int get hashCode =>
      Object.hash(id, email, username, createdAt, avatarUrl, role, isBanned);
}

/// Username validation matching Al-Qari-Website (`onlyLatin`, max 24 chars).
abstract final class ProfileValidators {
  static final RegExp _usernameRegex = RegExp(r'^[a-zA-Z0-9_-]{1,24}$');

  static bool isValidUsername(String input) =>
      _usernameRegex.hasMatch(input.trim());
}
