import 'package:danna_app/core/models/model_helpers.dart';
import 'package:danna_app/core/models/patient_profile.dart';
import 'package:danna_app/core/network/api_client.dart';

/// Patient-profile endpoints used by the profile feature.
class ProfileRepository {
  ProfileRepository(this._api);

  final ApiClient _api;

  Future<PatientProfile> patientProfile() async {
    final response = await _api.get('/api/mobile/patient-profile');
    return PatientProfile.fromJson(_payload(response));
  }

  Future<PatientProfile> updatePatientProfile(Map<String, dynamic> body) async {
    final response = await _api.patch(
      '/api/mobile/patient-profile',
      body: body,
    );
    return PatientProfile.fromJson(_payload(response));
  }

  /// Accepts both the wrapped (`{"data": {...}}`) and bare response shapes.
  Map<String, dynamic> _payload(dynamic response) {
    final map = jsonMap(response);
    final data = map['data'];
    return data is Map ? jsonMap(data) : map;
  }
}
