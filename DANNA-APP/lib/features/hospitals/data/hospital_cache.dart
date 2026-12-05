import 'dart:convert';

import 'package:danna_app/core/constants/api_constants.dart';
import 'package:danna_app/core/models/hospital.dart';
import 'package:danna_app/core/models/paginated.dart';
import 'package:shared_preferences/shared_preferences.dart';

bool _isFresh(DateTime savedAt) =>
    DateTime.now().difference(savedAt) <= ApiConstants.hospitalCacheFreshFor;

/// A previously fetched hospital page plus the time it was stored.
class CachedHospitalPage {
  const CachedHospitalPage(this.page, this.savedAt);

  final Paginated<HospitalSummary> page;
  final DateTime savedAt;

  bool get isFresh => _isFresh(savedAt);
}

/// A previously fetched hospital detail plus the time it was stored.
class CachedHospitalDetail {
  const CachedHospitalDetail(this.hospital, this.savedAt);

  final HospitalSummary hospital;
  final DateTime savedAt;

  bool get isFresh => _isFresh(savedAt);
}

/// Small, typed local cache used for stale-while-revalidate hospital lists.
///
/// Writes are intentionally fire-and-forget: a cache failure must never block
/// or break the UI. Only non-secret display data is stored here.
class HospitalPageCache {
  HospitalPageCache(this._prefs);

  static const String _prefix = 'danna.hospital_page.';

  final SharedPreferences _prefs;

  CachedHospitalPage? read(String key) {
    final raw = _prefs.getString('$_prefix$key');
    if (raw == null || raw.isEmpty) return null;

    try {
      final payload = jsonDecode(raw);
      if (payload is! Map) return null;

      final savedAt =
          DateTime.tryParse(payload['saved_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0);
      final page = Paginated<HospitalSummary>.fromJson(
        payload['page'],
        HospitalSummary.fromJson,
      );
      return CachedHospitalPage(page, savedAt);
    } catch (_) {
      // A corrupt or outdated entry is simply treated as a cache miss.
      return null;
    }
  }

  Future<void> write(String key, Paginated<HospitalSummary> page) async {
    try {
      final payload = <String, dynamic>{
        'version': 1,
        'saved_at': DateTime.now().toIso8601String(),
        'page': page.toJson((hospital) => hospital.toJson()),
      };
      await _prefs.setString('$_prefix$key', jsonEncode(payload));
    } catch (_) {
      // The network result is still shown in memory; persistence is optional.
    }
  }

  CachedHospitalDetail? readDetail(int id) {
    final raw = _prefs.getString('${_prefix}detail.$id');
    if (raw == null || raw.isEmpty) return null;

    try {
      final payload = jsonDecode(raw);
      if (payload is! Map) return null;

      final savedAt =
          DateTime.tryParse(payload['saved_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0);
      final hospital = HospitalSummary.fromJson(
        Map<String, dynamic>.from(payload['hospital'] as Map),
      );
      return CachedHospitalDetail(hospital, savedAt);
    } catch (_) {
      return null;
    }
  }

  Future<void> writeDetail(int id, HospitalSummary hospital) async {
    try {
      final payload = <String, dynamic>{
        'version': 1,
        'saved_at': DateTime.now().toIso8601String(),
        'hospital': hospital.toJson(),
      };
      await _prefs.setString('${_prefix}detail.$id', jsonEncode(payload));
    } catch (_) {
      // Cache persistence must never affect the detail screen.
    }
  }
}
