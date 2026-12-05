import 'package:danna_app/core/models/model_helpers.dart';
import 'package:danna_app/core/models/newborn.dart';
import 'package:danna_app/core/network/api_client.dart';

/// Baby profiles belonging to the current user (mobile API only).
class NewbornsRepository {
  NewbornsRepository(this._api);

  final ApiClient _api;

  Future<List<Newborn>> list() async {
    final response = await _api.get('/api/mobile/newborns');
    return _rawList(response).map(Newborn.fromJson).toList(growable: false);
  }

  Future<Newborn> detail(int id) async {
    final response = await _api.get('/api/mobile/newborns/$id');
    return _single(response);
  }

  Future<Newborn> create(Map<String, dynamic> body) async {
    final response = await _api.post('/api/mobile/newborns', body: body);
    return _single(response);
  }

  Future<Newborn> update(int id, Map<String, dynamic> body) async {
    final response = await _api.patch('/api/mobile/newborns/$id', body: body);
    return _single(response);
  }

  Future<void> delete(int id) async {
    await _api.delete('/api/mobile/newborns/$id');
  }

  /// Accepts both a bare profile map and the API's `{"data": ...}` envelope.
  static Newborn _single(dynamic response) {
    final map = jsonMap(response);
    final data = map['data'];
    if (data is Map) return Newborn.fromJson(jsonMap(data));
    return Newborn.fromJson(map);
  }

  /// Accepts a bare list, `{"data": [...]}`, or a nested data envelope.
  static List<Map<String, dynamic>> _rawList(dynamic response) {
    if (response is List) return jsonMapList(response);
    final map = jsonMap(response);
    final data = map['data'];
    if (data is List) return jsonMapList(data);
    if (data is Map) {
      final inner = jsonMap(data);
      return jsonMapList(inner['data'] ?? inner['newborns'] ?? inner['items']);
    }
    return jsonMapList(map['newborns'] ?? map['items'] ?? map['results']);
  }
}
