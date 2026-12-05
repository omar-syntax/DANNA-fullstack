import 'package:danna_app/core/providers/core_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/demo_doctors.dart';
import '../data/doctors_repository.dart';

final doctorsRepositoryProvider = Provider<DoctorsRepository>((ref) {
  return DoctorsRepository(ref.watch(apiClientProvider));
});

final doctorsProvider = FutureProvider<List<DemoDoctor>>((ref) async {
  final page = await ref.watch(doctorsRepositoryProvider).list();
  return page.items;
});

final doctorDetailProvider = FutureProvider.family<DemoDoctor, int>((ref, id) {
  return ref.watch(doctorsRepositoryProvider).detail(id);
});
