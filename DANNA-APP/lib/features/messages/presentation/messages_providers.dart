import 'package:danna_app/core/constants/api_constants.dart';
import 'package:danna_app/core/models/message.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/messages_repository.dart';

export '../data/messages_repository.dart' show messagesRepositoryProvider;

/// Refreshes the inbox while it is watched. A failed refresh keeps the last
/// known list and never terminates the stream.
final messageThreadsProvider = StreamProvider<List<MessageThread>>((
  ref,
) async* {
  final repository = ref.read(messagesRepositoryProvider);
  List<MessageThread> lastKnown = const <MessageThread>[];
  var firstAttempt = true;

  while (true) {
    var failed = false;
    try {
      lastKnown = await repository.threads();
    } catch (_) {
      // Transient failures must not kill the refresh loop.
      failed = true;
    }

    if (!failed || firstAttempt) yield lastKnown;
    firstAttempt = false;

    await Future<void>.delayed(ApiConstants.messagesPollInterval);
  }
});

final unreadMessagesProvider = Provider<int>((ref) {
  final threads = ref.watch(messageThreadsProvider).value;
  if (threads == null) return 0;
  return threads.fold<int>(0, (total, thread) => total + thread.unreadCount);
});

final threadDetailProvider =
    StreamProvider.family<
      ({MessageThread thread, List<ChatMessage> messages}),
      int
    >((ref, id) async* {
      final repository = ref.read(messagesRepositoryProvider);
      ({MessageThread thread, List<ChatMessage> messages})? lastKnown;
      var firstAttempt = true;

      while (true) {
        try {
          lastKnown = await repository.thread(id);
        } catch (_) {
          if (firstAttempt) rethrow;
          // Keep rendering the last successful conversation during outages.
        }

        if (lastKnown != null) yield lastKnown;
        firstAttempt = false;
        await Future<void>.delayed(ApiConstants.messagesPollInterval);
      }
    });

