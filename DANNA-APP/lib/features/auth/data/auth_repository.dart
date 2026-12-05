import 'package:danna_app/core/models/model_helpers.dart';
import 'package:danna_app/core/models/user.dart';
import 'package:danna_app/core/network/api_client.dart';

/// All account-related endpoints. No widget talks to the API directly.
class AuthRepository {
  AuthRepository(this._api);

  final ApiClient _api;

  Future<({String token, AppUser user})> login({
    required String email,
    required String password,
  }) async {
    final response = await _api.post(
      '/api/mobile/login',
      body: {'email': email.trim().toLowerCase(), 'password': password},
    );
    return _session(response);
  }

  Future<({String token, AppUser user})> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String languageCode,
  }) async {
    final response = await _api.post(
      '/api/mobile/register',
      body: {
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'phone': phone.trim(),
        'password': password,
        'password_confirmation': password,
        'preferred_language': languageCode,
        'privacy_accepted': true,
      },
    );
    return _session(response);
  }

  Future<AppUser> currentUser() async {
    final response = await _api.get('/api/mobile/user');
    return AppUser.fromJson(_data(response));
  }

  Future<void> logout() async {
    await _api.post('/api/mobile/logout');
  }

  Future<AppUser> updateProfile(Map<String, dynamic> body) async {
    final response = await _api.patch('/api/mobile/profile', body: body);
    return AppUser.fromJson(_data(response));
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _api.patch(
      '/api/mobile/password',
      body: {
        'current_password': currentPassword,
        'password': newPassword,
        'password_confirmation': newPassword,
      },
    );
  }

  Future<void> forgotPassword(String email) async {
    await _api.post(
      '/api/mobile/forgot-password',
      body: {'email': email.trim().toLowerCase()},
    );
  }

  Future<void> resetPassword({
    required String token,
    required String email,
    required String password,
  }) async {
    await _api.post(
      '/api/mobile/reset-password',
      body: {
        'token': token,
        'email': email.trim().toLowerCase(),
        'password': password,
        'password_confirmation': password,
      },
    );
  }

  ({String token, AppUser user}) _session(dynamic response) {
    final data = _data(response);
    final rawToken = data['token'];
    if (rawToken is! String || rawToken.isEmpty || rawToken == 'null') {
      throw StateError('The server did not return a valid session token.');
    }
    final user = AppUser.fromJson(jsonMap(data['user']));
    return (token: rawToken, user: user);
  }

  Map<String, dynamic> _data(dynamic response) =>
      jsonMap(jsonMap(response)['data']);
}
