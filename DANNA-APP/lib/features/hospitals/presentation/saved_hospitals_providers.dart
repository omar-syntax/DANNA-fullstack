import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/models/hospital.dart';
import '../../../core/providers/core_providers.dart';
import 'hospitals_providers.dart';

/// Persists a compact snapshot of saved hospitals so the Saved tab still works
/// on a cold start or while the device is offline.
class SavedHospitalsStore {
  SavedHospitalsStore(this._prefs);

  static const String _key = 'danna.saved_hospitals.v1';

  final SharedPreferences _prefs;

  List<HospitalSummary> read() {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return const <HospitalSummary>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const <HospitalSummary>[];
      return decoded
          .whereType<Map>()
          .map(
            (item) => HospitalSummary.fromJson(Map<String, dynamic>.from(item)),
          )
          .where((hospital) => hospital.id > 0)
          .toList(growable: false);
    } catch (_) {
      return const <HospitalSummary>[];
    }
  }

  Future<void> write(List<HospitalSummary> hospitals) async {
    try {
      await _prefs.setString(
        _key,
        jsonEncode(
          hospitals
              .map((hospital) => hospital.toJson())
              .toList(growable: false),
        ),
      );
    } catch (_) {
      // Saving must never block or break the UI.
    }
  }
}

final savedHospitalsStoreProvider = Provider<SavedHospitalsStore>(
  (ref) =>
      SavedHospitalsStore(ref.watch(appPreferencesProvider).sharedPreferences),
);

final savedHospitalsProvider =
    NotifierProvider<SavedHospitalsNotifier, List<HospitalSummary>>(
      SavedHospitalsNotifier.new,
    );

class SavedHospitalsNotifier extends Notifier<List<HospitalSummary>> {
  bool _refreshing = false;

  @override
  List<HospitalSummary> build() => ref.read(savedHospitalsStoreProvider).read();

  bool contains(int hospitalId) =>
      state.any((hospital) => hospital.id == hospitalId);

  Future<void> toggle(HospitalSummary hospital) async {
    final exists = contains(hospital.id);
    state = exists
        ? state.where((item) => item.id != hospital.id).toList(growable: false)
        : <HospitalSummary>[hospital, ...state];
    await ref.read(savedHospitalsStoreProvider).write(state);
  }

  Future<void> remove(int hospitalId) async {
    state = state
        .where((hospital) => hospital.id != hospitalId)
        .toList(growable: false);
    await ref.read(savedHospitalsStoreProvider).write(state);
  }

  /// Refreshes saved snapshots from the real API. Failures are ignored so the
  /// locally cached copy remains available.
  Future<void> refresh() async {
    if (_refreshing) return;
    final current = state;
    if (current.isEmpty) return;
    _refreshing = true;
    try {
      final repository = ref.read(hospitalsRepositoryProvider);
      final refreshed = await Future.wait(
        current.map((hospital) async {
          try {
            return await repository.detail(hospital.id);
          } catch (_) {
            return hospital;
          }
        }),
      );
      state = refreshed;
      await ref.read(savedHospitalsStoreProvider).write(state);
    } finally {
      _refreshing = false;
    }
  }
}

/// Exposed for the card actions without pulling the whole list.
final isHospitalSavedProvider = Provider.family<bool, int>(
  (ref, hospitalId) => ref
      .watch(savedHospitalsProvider)
      .any((hospital) => hospital.id == hospitalId),
);
