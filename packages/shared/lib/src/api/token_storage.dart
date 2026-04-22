import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Wraps flutter_secure_storage for auth token persistence.
///
/// Keys are namespaced per role so the customer and partner apps — which
/// can theoretically share a device — don't step on each other.
class TokenStorage {
  TokenStorage({String role = 'customer'})
      : _tokenKey = 'drivehub.${role}.token';

  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  final String _tokenKey;

  Future<String?> read() => _storage.read(key: _tokenKey);

  Future<void> write(String token) =>
      _storage.write(key: _tokenKey, value: token);

  Future<void> clear() => _storage.delete(key: _tokenKey);
}
