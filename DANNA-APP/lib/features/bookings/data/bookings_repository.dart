import 'package:danna_app/core/models/booking.dart';
import 'package:danna_app/core/models/model_helpers.dart';
import 'package:danna_app/core/models/paginated.dart';
import 'package:danna_app/core/network/api_client.dart';

/// All mobile booking endpoints. No widget talks to the API directly.
class BookingsRepository {
  BookingsRepository(this._api);

  final ApiClient _api;

  Future<Paginated<Booking>> list({int page = 1}) async {
    final response = await _api.get(
      '/api/mobile/bookings',
      query: <String, dynamic>{'page': page},
    );
    return Paginated<Booking>.fromJson(response, Booking.fromJson);
  }

  Future<Booking> detail(int id) async {
    final response = await _api.get('/api/mobile/bookings/$id');
    return Booking.fromJson(_payload(response));
  }

  Future<Booking> create(Map<String, dynamic> body) async {
    final response = await _api.post('/api/mobile/bookings', body: body);
    return Booking.fromJson(_payload(response));
  }

  Future<Booking> cancel(int id, {String? reason}) async {
    final response = await _api.post(
      '/api/mobile/bookings/$id/cancel',
      body: <String, dynamic>{
        if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
      },
    );
    return Booking.fromJson(_payload(response));
  }

  Future<BookingDocument> uploadDocument(
    int bookingId, {
    required String filePath,
    required String documentType,
  }) async {
    final response = await _api.upload(
      '/api/mobile/bookings/$bookingId/documents',
      fields: <String, dynamic>{'document_type': documentType.trim()},
      filePath: filePath,
      fieldName: 'document',
    );
    return BookingDocument.fromJson(_payload(response));
  }

  Future<({String url, DateTime? expiresAt})> downloadUrl(
    int bookingId,
    int documentId,
  ) async {
    final response = await _api.get(
      '/api/mobile/bookings/$bookingId/documents/$documentId/download-url',
    );
    final data = _payload(response);
    final rawUrl = jsonString(data['url']);
    final url = rawUrl.isNotEmpty ? rawUrl : jsonString(data['download_url']);
    return (url: url, expiresAt: jsonDate(data['expires_at']));
  }

  /// The mobile endpoints wrap single resources in a `data` envelope.
  Map<String, dynamic> _payload(dynamic response) {
    final data = jsonMap(response)['data'];
    if (data is Map && data.isNotEmpty) return jsonMap(data);
    return jsonMap(response);
  }
}
