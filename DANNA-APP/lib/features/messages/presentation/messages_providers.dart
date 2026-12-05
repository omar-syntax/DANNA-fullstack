import 'package:danna_app/core/constants/api_constants.dart';
import 'package:danna_app/core/models/message.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/messages_repository.dart';

export '../data/messages_repository.dart' show messagesRepositoryProvider;

/// Polls the inbox for as long as it is watched. A failed poll keeps the last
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
      // Transient failures must not kill the polling loop.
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
    FutureProvider.family<
      ({MessageThread thread, List<ChatMessage> messages}),
      int
    >((ref, id) => ref.read(messagesRepositoryProvider).thread(id));
