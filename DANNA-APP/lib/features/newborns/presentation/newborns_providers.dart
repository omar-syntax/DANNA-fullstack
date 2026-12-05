import 'package:danna_app/core/models/newborn.dart';
import 'package:danna_app/core/providers/core_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/newborns_repository.dart';

final newbornsRepositoryProvider = Provider<NewbornsRepository>(
  (ref) => NewbornsRepository(ref.watch(apiClientProvider)),
);

final newbornsProvider = FutureProvider<List<Newborn>>((ref) async {
  return ref.read(newbornsRepositoryProvider).list();
});

/// Detail provider used by the form to prefill an existing profile.
final newbornDetailProvider = FutureProvider.family<Newborn, int>((ref, id) {
  return ref.read(newbornsRepositoryProvider).detail(id);
});
