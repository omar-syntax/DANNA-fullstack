import 'package:danna_app/core/models/patient_profile.dart';
import 'package:danna_app/core/providers/core_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(apiClientProvider)),
);

final patientProfileProvider = FutureProvider<PatientProfile>((ref) async {
  final repo = ref.watch(profileRepositoryProvider);
  return repo.patientProfile();
});
