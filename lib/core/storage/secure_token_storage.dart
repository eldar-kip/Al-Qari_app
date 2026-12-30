import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'secure_token_storage.g.dart';

/// Persisted authentication credentials record.
typedef StoredSession = ({String token, String userId, String? role});

/// Abstraction over secure credential storage for testability.
abstract interface class TokenStorage {
  Future<String?> readToken();
  Future<StoredSession?> readSession();
  Future<void> saveSession({
    required String token,
    required String userId,
    String? role,
  });
  Future<void> updateRole(String role);
  Future<void> clearSession();
}

/// [FlutterSecureStorage]-backed implementation of [TokenStorage].
final class SecureTokenStorage implements TokenStorage {
  const SecureTokenStorage(this._storage);

  static const _keyToken = 'alqari_access_token';
  static const _keyUserId = 'alqari_user_id';
  static const _keyUserRole = 'alqari_user_role';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> readToken() => _storage.read(key: _keyToken);

  @override
  Future<StoredSession?> readSession() async {
    final token = await _storage.read(key: _keyToken);
    final userId = await _storage.read(key: _keyUserId);
    if (token == null || token.isEmpty || userId == null || userId.isEmpty) {
      return null;
    }
    final role = await _storage.read(key: _keyUserRole);
    return (token: token, userId: userId, role: role);
  }

  @override
  Future<void> saveSession({
    required String token,
    required String userId,
    String? role,
  }) async {
    await Future.wait([
      _storage.write(key: _keyToken, value: token),
      _storage.write(key: _keyUserId, value: userId),
      if (role != null) _storage.write(key: _keyUserRole, value: role),
    ]);
  }

  @override
  Future<void> updateRole(String role) =>
      _storage.write(key: _keyUserRole, value: role);

  @override
  Future<void> clearSession() async {
    await Future.wait([
      _storage.delete(key: _keyToken),
      _storage.delete(key: _keyUserId),
      _storage.delete(key: _keyUserRole),
    ]);
  }
}

@Riverpod(keepAlive: true)
TokenStorage tokenStorage(Ref ref) {
  const storage = FlutterSecureStorage();
  return const SecureTokenStorage(storage);
}
