import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/api_constants.dart';

/// Owns the Bearer token and guarantees that a missing/blank token is never
/// persisted as the literal string `"null"` (a bug in the legacy client).
class TokenStorage {
  TokenStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  String? _token;
  bool _loaded = false;

  Future<void> load() async {
    final value = await _storage.read(key: ApiConstants.tokenKey);
    _token = _isValid(value) ? value!.trim() : null;
    _loaded = true;
  }

  String? get token => _loaded ? _token : null;
  bool get isAuthenticated => token != null;

  Future<void> save(String? value) async {
    if (!_isValid(value)) {
      await clear();
      return;
    }
    _token = value!.trim();
    await _storage.write(key: ApiConstants.tokenKey, value: _token);
  }

  Future<void> clear() async {
    _token = null;
    await _storage.delete(key: ApiConstants.tokenKey);
  }

  static bool _isValid(String? value) {
    if (value == null) return false;
    final trimmed = value.trim();
    return trimmed.isNotEmpty && trimmed.toLowerCase() != 'null';
  }
}
