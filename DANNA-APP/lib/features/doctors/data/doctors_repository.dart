import 'package:danna_app/core/models/model_helpers.dart';
import 'package:danna_app/core/models/paginated.dart';
import 'package:danna_app/core/network/api_client.dart';

import 'demo_doctors.dart';

class DoctorsRepository {
  DoctorsRepository(this._api);

  final ApiClient _api;

  Future<Paginated<DemoDoctor>> list({String? search, String? specialty}) async {
    final response = await _api.get(
      '/api/mobile/doctors',
      query: <String, dynamic>{
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (specialty != null && specialty.trim().isNotEmpty)
          'specialty': specialty.trim(),
      },
    );
    return Paginated<DemoDoctor>.fromJson(response, DemoDoctor.fromJson);
  }

  Future<DemoDoctor> detail(int id) async {
    final response = await _api.get('/api/mobile/doctors/$id');
    final data = jsonMap(response)['data'];
    return DemoDoctor.fromJson(jsonMap(data));
  }
}
