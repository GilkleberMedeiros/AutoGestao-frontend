import "dart:convert";
import "package:flutter_secure_storage/flutter_secure_storage.dart";

// Manages and store raw user credentials (email, password).
// Uses flutter_secure_storage for safe, hardware level
// protection storage on mobile.
class RawCredentialsManager {
  static const _credentialsKey = "user_credentials";

  final FlutterSecureStorage _secureStorage;

  RawCredentialsManager({FlutterSecureStorage? secureStorage})
    : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  Future<void> setCredentials({
    required String email,
    required String password,
  }) async {
    final Map<String, String> credentials = {
      "email": email,
      "password": password,
    };

    final credentialsString = jsonEncode(credentials);

    await _secureStorage.write(key: _credentialsKey, value: credentialsString);
  }

  Future<Map<String, String>> getCredentials() async {
    final String? credentialsString = await _secureStorage.read(
      key: _credentialsKey,
    );
    if (credentialsString == null) {
      return {};
    }

    final Map<String, String> credentials = Map<String, String>.from(
      jsonDecode(credentialsString) as Map<String, dynamic>,
    );

    return credentials;
  }

  Future<void> deleteCredentials() async {
    await _secureStorage.delete(key: _credentialsKey);
  }

  Future<bool> hasCredentials() async {
    final String? credentialsString = await _secureStorage.read(
      key: _credentialsKey,
    );
    return credentialsString != null && credentialsString.isNotEmpty;
  }
}
