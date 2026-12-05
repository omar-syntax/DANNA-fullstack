import 'package:danna_app/core/models/hospital.dart';
import 'package:danna_app/core/models/model_helpers.dart';
import 'package:danna_app/core/models/paginated.dart';
import 'package:danna_app/core/network/api_client.dart';

/// Hospital discovery. Only the public mobile endpoints are used here.
class HospitalsRepository {
  HospitalsRepository(this._api);

  final ApiClient _api;

  Future<Paginated<HospitalSummary>> search({
    String search = '',
    String? city,
    String? governorate,
    bool availableOnly = false,
    String sort = 'name',
    int page = 1,
    int perPage = 15,
  }) async {
    final query = <String, dynamic>{
      'page': page,
      'per_page': perPage,
      if (search.trim().isNotEmpty) 'search': search.trim(),
      if (city != null && city.isNotEmpty) 'city': city,
      if (governorate != null && governorate.isNotEmpty)
        'governorate': governorate,
      if (availableOnly) 'available_beds_only': 1,
      if (sort == 'name' || sort == 'availability') 'sort': sort,
    };
    final response = await _api.get('/api/mobile/hospitals', query: query);
    return Paginated<HospitalSummary>.fromJson(
      response,
      HospitalSummary.fromJson,
    );
  }

  Future<HospitalSummary> detail(int id) async {
    final response = await _api.get('/api/mobile/hospitals/$id');
    return HospitalSummary.fromJson(jsonMap(jsonMap(response)['data']));
  }
}
