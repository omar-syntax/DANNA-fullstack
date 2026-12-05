import 'model_helpers.dart';

/// A newborn belonging to the current user.
class Newborn {
  final int id;
  final String fullName;
  final DateTime? dateOfBirth;
  final String gender;
  final String medicalNotes;
  final String requiredCareDetails;
  final String currentLocation;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Newborn({
    this.id = 0,
    this.fullName = '',
    this.dateOfBirth,
    this.gender = '',
    this.medicalNotes = '',
    this.requiredCareDetails = '',
    this.currentLocation = '',
    this.createdAt,
    this.updatedAt,
  });

  factory Newborn.fromJson(Map<String, dynamic> json) => Newborn(
    id: jsonId(json['id']) ?? 0,
    fullName: jsonString(json['full_name']),
    dateOfBirth: jsonDate(json['date_of_birth']),
    gender: jsonString(json['gender']),
    medicalNotes: jsonString(json['medical_notes']),
    requiredCareDetails: jsonString(json['required_care_details']),
    currentLocation: jsonString(json['current_location']),
    createdAt: jsonDate(json['created_at']),
    updatedAt: jsonDate(json['updated_at']),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'full_name': fullName,
    'date_of_birth': formatDateOnly(dateOfBirth),
    'gender': gender,
    'medical_notes': medicalNotes,
    'required_care_details': requiredCareDetails,
    'current_location': currentLocation,
    'created_at': createdAt?.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
  };
}
