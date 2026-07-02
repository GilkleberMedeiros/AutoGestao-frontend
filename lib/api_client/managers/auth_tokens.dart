import "package:flutter_secure_storage/flutter_secure_storage.dart";

// Manages and store access and refresh tokens.
// Uses flutter_secure_storage for safe, hardware level
// protection storage on mobile.
class AuthTokensManager {
  static const _accessKey = "user_access_token";
  static const _refreshKey = "user_refresh_token";

  final FlutterSecureStorage _secureStorage;

  AuthTokensManager({FlutterSecureStorage? secureStorage})
    : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  Future<void> setAccessToken(String token) async {
    await _secureStorage.write(key: _accessKey, value: token);
  }

  Future<String?> getAccessToken() async {
    final String? token = await _secureStorage.read(key: _accessKey);
    return token;
  }

  Future<void> deleteAccessToken() async {
    await _secureStorage.delete(key: _accessKey);
  }

  Future<void> setRefreshToken(String token) async {
    await _secureStorage.write(key: _refreshKey, value: token);
  }

  Future<String?> getRefreshToken() async {
    final String? token = await _secureStorage.read(key: _refreshKey);
    return token;
  }

  Future<void> deleteRefreshToken() async {
    await _secureStorage.delete(key: _refreshKey);
  }

  Future<bool> hasAccessToken() async {
    final String? token = await _secureStorage.read(key: _accessKey);
    return token != null && token.isNotEmpty;
  }

  Future<bool> hasRefreshToken() async {
    final String? token = await _secureStorage.read(key: _refreshKey);
    return token != null && token.isNotEmpty;
  }
}
