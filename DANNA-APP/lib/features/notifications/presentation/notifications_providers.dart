import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/models/booking.dart';
import '../../../core/models/message.dart';
import '../../../core/providers/core_providers.dart';
import '../../../l10n/generated/app_localizations.dart'
    show AppLocalizations, lookupAppLocalizations;
import '../../auth/presentation/locale_controller.dart' show localeProvider;
import '../../bookings/presentation/bookings_providers.dart'
    show bookingsProvider;
import '../../messages/presentation/messages_providers.dart'
    show messageThreadsProvider;

/// One entry in the locally derived notifications inbox.
///
/// Titles are localized when the entry is created so the list stays immutable.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    this.subtitle,
    required this.at,
    required this.isRead,
    required this.icon,
    required this.route,
  });

  /// Stable identifier, e.g. `booking-9-accepted` or `message-3`.
  final String id;
  final String title;
  final String? subtitle;
  final DateTime at;
  final bool isRead;
  final IconData icon;
  final String route;
}

/// Localizations for the provider so notification titles follow locale changes.
final _notificationsL10nProvider = Provider<AppLocalizations>((ref) {
  return lookupAppLocalizations(ref.watch(localeProvider));
});

/// Refreshes booking status while the notifications inbox is open.
///
/// Message threads already poll in [messageThreadsProvider]; bookings are a
/// FutureProvider, so this keeps status changes arriving without adding a new
/// backend endpoint.
final bookingStatusPollingProvider = Provider<void>((ref) {
  final timer = Timer.periodic(ApiConstants.bookingsPollInterval, (_) {
    ref.invalidate(bookingsProvider);
  });
  ref.onDispose(timer.cancel);
});

/// Derives an inbox from the already polled bookings and message threads.
///
/// No extra requests are issued: this only reads the two existing providers and
/// the persisted "last seen" markers.
final notificationsProvider = Provider<AsyncValue<List<AppNotification>>>((
  ref,
) {
  final bookings = ref.watch(bookingsProvider);
  final threads = ref.watch(messageThreadsProvider);
  final preferences = ref.watch(appPreferencesProvider);
  final l10n = ref.watch(_notificationsL10nProvider);

  final hasBookings = bookings.hasValue;
  final hasThreads = threads.hasValue;

  if ((bookings.isLoading && !hasBookings) ||
      (threads.isLoading && !hasThreads)) {
    return const AsyncValue<List<AppNotification>>.loading();
  }

  if (bookings.hasError && threads.hasError && !hasBookings && !hasThreads) {
    return AsyncValue<List<AppNotification>>.error(
      bookings.error!,
      bookings.stackTrace ?? StackTrace.empty,
    );
  }

  final byId = <String, AppNotification>{};
  void add(AppNotification notification) {
    byId.putIfAbsent(notification.id, () => notification);
  }

  final lastSeenBooking = preferences.lastSeenBookingStatus;
  final firstRunCutoff = DateTime.now().subtract(const Duration(days: 7));
  for (final booking in bookings.value?.items ?? const <Booking>[]) {
    final updatedAt = booking.updatedAt;
    if (updatedAt == null) continue;

    final isNew = lastSeenBooking == null
        ? updatedAt.isAfter(firstRunCutoff)
        : updatedAt.isAfter(lastSeenBooking);
    if (!isNew) continue;

    final status = _bookingStatusLabel(booking.status, l10n);
    add(
      AppNotification(
        id: 'booking-${booking.id}-${booking.status.code}',
        title: l10n.notificationBookingStatus(booking.bookingReference, status),
        subtitle: _bookingSubtitle(booking),
        at: updatedAt,
        isRead: lastSeenBooking != null && updatedAt.isBefore(lastSeenBooking),
        icon: Icons.calendar_month_outlined,
        route: '/booking/${booking.id}',
      ),
    );
  }

  final lastSeenMessage = preferences.lastSeenMessage;
  for (final thread in threads.value ?? const <MessageThread>[]) {
    final lastMessageAt = thread.lastMessageAt;
    final isNewMessage =
        lastMessageAt != null &&
        (lastSeenMessage == null || lastMessageAt.isAfter(lastSeenMessage));
    if (!thread.hasUnread && !isNewMessage) continue;

    final at =
        lastMessageAt ??
        thread.createdAt ??
        DateTime.fromMillisecondsSinceEpoch(0);
    final hospitalName = thread.hospital?.name.trim() ?? '';
    final subject = thread.subject.trim();
    add(
      AppNotification(
        id: 'message-${thread.id}',
        title: l10n.notificationNewMessage(
          hospitalName.isEmpty ? l10n.messagesTitle : hospitalName,
        ),
        subtitle: subject.isEmpty ? null : subject,
        at: at,
        isRead: lastSeenMessage != null && at.isBefore(lastSeenMessage),
        icon: Icons.chat_bubble_outline,
        route: '/messages/${thread.id}',
      ),
    );
  }

  final notifications = byId.values.toList(growable: false)
    ..sort((a, b) => b.at.compareTo(a.at));

  return AsyncValue<List<AppNotification>>.data(notifications);
});

/// Number of currently unread derived notifications (0 while loading/error).
final unreadNotificationsProvider = Provider<int>((ref) {
  final notifications = ref.watch(notificationsProvider);
  return notifications.value
          ?.where((notification) => !notification.isRead)
          .length ??
      0;
});

/// Marks both categories as seen and refreshes the derived inbox.
Future<void> markAllRead(WidgetRef ref) async {
  final now = DateTime.now();
  final preferences = ref.read(appPreferencesProvider);
  await preferences.setLastSeenBookingStatus(now);
  await preferences.setLastSeenMessage(now);
  ref.invalidate(notificationsProvider);
}

/// Marks booking status changes up to [at] as seen.
Future<void> markBookingStatusSeen(WidgetRef ref, DateTime at) async {
  await ref.read(appPreferencesProvider).setLastSeenBookingStatus(at);
  ref.invalidate(notificationsProvider);
}

/// Marks message threads up to [at] as seen.
Future<void> markMessagesSeen(WidgetRef ref, DateTime at) async {
  await ref.read(appPreferencesProvider).setLastSeenMessage(at);
  ref.invalidate(notificationsProvider);
}

String _bookingStatusLabel(BookingStatus status, AppLocalizations l10n) =>
    switch (status) {
      BookingStatus.pendingReview => l10n.statusPendingReview,
      BookingStatus.additionalInformationRequired => l10n.statusAdditionalInfo,
      BookingStatus.accepted => l10n.statusAccepted,
      BookingStatus.rejected => l10n.statusRejected,
      BookingStatus.cancelled => l10n.statusCancelled,
      BookingStatus.confirmed => l10n.statusConfirmed,
      BookingStatus.completed => l10n.statusCompleted,
      BookingStatus.unknown => l10n.statusUnknown,
    };

String? _bookingSubtitle(Booking booking) {
  final hospital = booking.hospital?.name.trim() ?? '';
  if (hospital.isNotEmpty) return hospital;
  final reason = booking.reasonText.trim();
  return reason.isEmpty ? null : reason;
}
