import 'package:shared_preferences/shared_preferences.dart';

import '../constants/api_constants.dart';

/// Small, typed wrapper around the few non-secret local preferences.
class AppPreferences {
  AppPreferences(this._prefs);

  final SharedPreferences _prefs;

  /// Shared cache storage for typed, non-secret UI data.
  SharedPreferences get sharedPreferences => _prefs;

  String? get localeCode => _prefs.getString(ApiConstants.localeKey);
  Future<void> setLocaleCode(String code) =>
      _prefs.setString(ApiConstants.localeKey, code);

  bool get onboardingComplete =>
      _prefs.getBool(ApiConstants.onboardingKey) ?? false;
  Future<void> completeOnboarding() =>
      _prefs.setBool(ApiConstants.onboardingKey, true);

  DateTime? get lastSeenBookingStatus {
    final raw = _prefs.getString(ApiConstants.lastSeenBookingKey);
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> setLastSeenBookingStatus(DateTime value) => _prefs.setString(
    ApiConstants.lastSeenBookingKey,
    value.toIso8601String(),
  );

  DateTime? get lastSeenMessage {
    final raw = _prefs.getString(ApiConstants.lastSeenMessageKey);
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> setLastSeenMessage(DateTime value) => _prefs.setString(
    ApiConstants.lastSeenMessageKey,
    value.toIso8601String(),
  );
}
