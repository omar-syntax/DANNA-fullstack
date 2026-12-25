import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/async_states.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../bookings/presentation/bookings_providers.dart';
import '../../messages/presentation/messages_providers.dart';
import 'notifications_providers.dart';

/// Inbox of booking status changes and new messages derived locally from the
/// providers that are already polled by the app.
class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(bookingStatusPollingProvider);
    final l10n = AppLocalizations.of(context);
    final notifications = ref.watch(notificationsProvider);
    final connectivity = ref.watch(isOnlineProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notificationsTitle),
        actions: <Widget>[
          IconActionButton(
            icon: Icons.done_all_rounded,
            tooltip: l10n.notificationsMarkAllRead,
            onPressed: () => unawaited(_markAllRead(ref)),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (connectivity.value == false)
              OfflineBanner(message: l10n.offlineMessage),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => _refresh(ref),
                child: notifications.when(
                  loading: () =>
                      _stateListView(child: LoadingView(message: l10n.loading)),
                  error: (error, _) => _stateListView(
                    child: ErrorView(
                      message: bookingErrorMessage(error, l10n),
                      retryLabel: l10n.retry,
                      onRetry: () => unawaited(_refresh(ref)),
                    ),
                  ),
                  data: (items) {
                    if (items.isEmpty) {
                      return _stateListView(
                        child: EmptyView(
                          icon: Icons.notifications_none,
                          title: l10n.notificationsEmpty,
                        ),
                      );
                    }
                    return ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        AppSpacing.lg,
                        AppSpacing.md,
                        AppSpacing.lg,
                        AppSpacing.xl,
                      ),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) => _NotificationTile(
                        notification: items[index],
                        l10n: l10n,
                        ref: ref,
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _stateListView({required Widget child}) {
  return LayoutBuilder(
    builder: (context, constraints) => ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      children: <Widget>[
        SizedBox(
          height: constraints.maxHeight,
          child: Center(child: child),
        ),
      ],
    ),
  );
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.l10n,
    required this.ref,
  });

  final AppNotification notification;
  final AppLocalizations l10n;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isBooking = notification.route.startsWith('/booking/');
    final tint = isBooking ? AppColors.primarySoft : AppColors.accentSoft;
    final foreground = isBooking ? AppColors.primary : AppColors.info;
    final subtitle = notification.subtitle;

    return ListTile(
      minTileHeight: 72,
      leading: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
            child: Icon(notification.icon, size: 22, color: foreground),
          ),
          if (!notification.isRead)
            Positioned(
              top: 2,
              right: 2,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: AppColors.danger,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: theme.colorScheme.surface,
                    width: 2,
                  ),
                ),
              ),
            ),
        ],
      ),
      title: Text(
        notification.title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: notification.isRead ? FontWeight.w500 : FontWeight.w700,
        ),
      ),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
      trailing: Text(
        _timeLabel(notification.at, l10n),
        maxLines: 1,
        style: theme.textTheme.labelSmall,
      ),
      onTap: () {
        unawaited(_markCategorySeen(ref, notification));
        context.push(notification.route);
      },
    );
  }
}

String _timeLabel(DateTime value, AppLocalizations l10n) {
  final now = DateTime.now();
  final age = now.difference(value);
  if (age >= Duration.zero && age < const Duration(minutes: 1)) {
    return l10n.justNow;
  }
  final local = value.toLocal();
  if (local.year == now.year &&
      local.month == now.month &&
      local.day == now.day) {
    return l10n.today;
  }
  return value.toIso8601String().substring(0, 10);
}

Future<void> _refresh(WidgetRef ref) async {
  ref.invalidate(bookingsProvider);
  ref.invalidate(messageThreadsProvider);
  ref.invalidate(notificationsProvider);
  try {
    await ref.read(bookingsProvider.future);
  } on Object {
    // The localized error state is rendered by notificationsProvider.
  }
  try {
    await ref.read(messageThreadsProvider.future);
  } on Object {
    // The polling provider keeps its last known list on failure.
  }
}

Future<void> _markAllRead(WidgetRef ref) async {
  try {
    await markAllRead(ref);
  } on Object {
    // Best effort: a failed local write must not surface a raw error.
  }
}

Future<void> _markCategorySeen(
  WidgetRef ref,
  AppNotification notification,
) async {
  try {
    if (notification.route.startsWith('/booking/')) {
      await markBookingStatusSeen(ref, notification.at);
    } else if (notification.route.startsWith('/messages/')) {
      await markMessagesSeen(ref, notification.at);
    }
  } on Object {
    // Best effort: navigation and the inbox stay usable either way.
  }
}
