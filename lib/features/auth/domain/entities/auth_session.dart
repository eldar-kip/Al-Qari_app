/// Permission roles supported by Al-Qari-Server.
enum UserRole {
  user,
  premium,
  moderator,
  admin;

  bool get isStaff => this == moderator || this == admin;

  static UserRole fromString(String? value) {
    return switch (value?.toLowerCase()) {
      'premium' => UserRole.premium,
      'moderator' => UserRole.moderator,
      'admin' => UserRole.admin,
      _ => UserRole.user,
    };
  }
}

/// Active authenticated user session stored locally.
final class AuthSession {
  const AuthSession({
    required this.token,
    required this.userId,
    this.role = UserRole.user,
  });

  final String token;
  final String userId;
  final UserRole role;

  bool get isStaff => role.isStaff;

  AuthSession copyWith({String? token, String? userId, UserRole? role}) {
    return AuthSession(
      token: token ?? this.token,
      userId: userId ?? this.userId,
      role: role ?? this.role,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is AuthSession &&
            other.token == token &&
            other.userId == userId &&
            other.role == role);
  }

  @override
  int get hashCode => Object.hash(token, userId, role);
}

/// Result returned when verifying a magic link token.
final class MagicLinkVerifyResult {
  const MagicLinkVerifyResult({
    required this.accessToken,
    required this.tokenType,
    required this.userId,
    required this.isNew,
  });

  final String accessToken;
  final String tokenType;
  final String userId;
  final bool isNew;
}
