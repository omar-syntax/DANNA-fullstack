import 'package:danna_app/core/models/message.dart';
import 'package:danna_app/core/models/model_helpers.dart';
import 'package:danna_app/core/network/api_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';

/// Talks only to the mobile messaging endpoints.
class MessagesRepository {
  MessagesRepository(this._api);

  final ApiClient _api;

  static const String _threadsPath = '/api/mobile/messages/threads';

  Future<List<MessageThread>> threads() async {
    final response = await _api.get(_threadsPath);
    return _threadMaps(response)
        .map(MessageThread.fromJson)
        .toList(growable: false);
  }

  Future<MessageThread> createThread({
    required int bookingId,
    required String subject,
  }) async {
    final response = await _api.post(
      _threadsPath,
      body: <String, dynamic>{
        'booking_id': bookingId,
        'subject': subject.trim(),
      },
    );
    return MessageThread.fromJson(jsonMap(_data(response)));
  }

  Future<({MessageThread thread, List<ChatMessage> messages})> thread(
    int id,
  ) async {
    final response = await _api.get('$_threadsPath/$id');
    final payload = jsonMap(_data(response));
    final messages = jsonMapList(payload['messages'])
        .map(ChatMessage.fromJson)
        .toList(growable: false);
    return (thread: MessageThread.fromJson(payload), messages: messages);
  }

  Future<ChatMessage> send(int threadId, String body) async {
    final response = await _api.post(
      '$_threadsPath/$threadId/messages',
      body: <String, dynamic>{'body': body.trim()},
    );
    return ChatMessage.fromJson(jsonMap(_data(response)));
  }

  Future<void> markRead(int threadId) async {
    await _api.post('$_threadsPath/$threadId/read');
  }

  /// Reads the `data` envelope without assuming whether it holds a list, a
  /// map or nothing at all.
  static dynamic _data(dynamic response) {
    if (response is! Map) return response;
    final map = jsonMap(response);
    return map.containsKey('data') ? map['data'] : map;
  }

  static List<Map<String, dynamic>> _threadMaps(dynamic response) {
    final payload = _data(response);
    if (payload is List) return jsonMapList(payload);
    final map = jsonMap(payload);
    final raw = map['threads'] ?? map['data'] ?? map['items'] ?? map['results'];
    return jsonMapList(raw);
  }
}

final messagesRepositoryProvider = Provider<MessagesRepository>(
  (ref) => MessagesRepository(ref.watch(apiClientProvider)),
);
