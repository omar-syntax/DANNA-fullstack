import 'model_helpers.dart';

/// The current user's patient profile.
class PatientProfile {
  final int id;
  final String address;
  final String city;
  final String governorate;
  final String emergencyContactName;
  final String emergencyContactPhone;

  const PatientProfile({
    this.id = 0,
    this.address = '',
    this.city = '',
    this.governorate = '',
    this.emergencyContactName = '',
    this.emergencyContactPhone = '',
  });

  factory PatientProfile.fromJson(Map<String, dynamic> json) => PatientProfile(
    id: jsonId(json['id']) ?? 0,
    address: jsonString(json['address']),
    city: jsonString(json['city']),
    governorate: jsonString(json['governorate']),
    emergencyContactName: jsonString(json['emergency_contact_name']),
    emergencyContactPhone: jsonString(json['emergency_contact_phone']),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'address': address,
    'city': city,
    'governorate': governorate,
    'emergency_contact_name': emergencyContactName,
    'emergency_contact_phone': emergencyContactPhone,
  };
}
