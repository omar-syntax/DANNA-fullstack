import 'model_helpers.dart';
import 'newborn.dart';
import 'patient_profile.dart';

/// Authenticated app user (also used for `data.user` in auth responses).
class AppUser {
  final int id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String status;
  final String preferredLanguage;
  final Map<String, dynamic> notificationPreferences;
  final DateTime? lastLoginAt;
  final PatientProfile? patientProfile;
  final List<Newborn> newborns;

  const AppUser({
    this.id = 0,
    this.name = '',
    this.email = '',
    this.phone = '',
    this.role = '',
    this.status = '',
    this.preferredLanguage = '',
    this.notificationPreferences = const <String, dynamic>{},
    this.lastLoginAt,
    this.patientProfile,
    this.newborns = const <Newborn>[],
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    final rawProfile = json['patient_profile'];
    final profile = rawProfile is Map && rawProfile.isNotEmpty
        ? PatientProfile.fromJson(jsonMap(rawProfile))
        : null;

    return AppUser(
      id: jsonId(json['id']) ?? 0,
      name: jsonString(json['name']),
      email: jsonString(json['email']),
      phone: jsonString(json['phone']),
      role: jsonString(json['role']),
      status: jsonString(json['status']),
      preferredLanguage: jsonString(json['preferred_language']),
      notificationPreferences: jsonMap(json['notification_preferences']),
      lastLoginAt: jsonDate(json['last_login_at']),
      patientProfile: profile,
      newborns: jsonMapList(json['newborns'])
          .map((item) => Newborn.fromJson(item))
          .toList(growable: false),
    );
  }
}
