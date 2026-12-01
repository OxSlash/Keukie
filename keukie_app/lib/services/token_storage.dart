import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TokenStorage {
  TokenStorage._();

  static final TokenStorage instance = TokenStorage._();

  static const String _keyToken = 'token';
  static const String _keyVerifier = 'auth_verifier';

  final FlutterSecureStorage _secure = const FlutterSecureStorage();

  Future<String?> readToken() => _readWithMigration(_keyToken);

  Future<void> writeToken(String token) => _write(_keyToken, token);

  Future<void> clearToken() => _clearBoth(_keyToken);

  Future<String?> readVerifier() => _readWithMigration(_keyVerifier);

  Future<void> writeVerifier(String verifier) => _write(_keyVerifier, verifier);

  Future<void> clearVerifier() => _clearBoth(_keyVerifier);

  static String? _normalize(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return value;
  }

  Future<String?> _readWithMigration(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final legacyValue = _normalize(prefs.getString(key));

    final String? secureValue;
    try {
      secureValue = _normalize(await _secure.read(key: key));
    } catch (_) {
      return legacyValue;
    }

    if (secureValue != null) {
      if (legacyValue != null) await prefs.remove(key);
      return secureValue;
    }

    if (legacyValue == null) return null;

    await _write(key, legacyValue);
    await prefs.remove(key);
    return legacyValue;
  }

  Future<void> _write(String key, String value) async {
    try {
      await _secure.write(key: key, value: value);
    } catch (_) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);
    }
  }

  Future<void> _clearBoth(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);

    try {
      await _secure.delete(key: key);
    } catch (_) {}
  }
}
