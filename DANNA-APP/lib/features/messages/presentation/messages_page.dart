// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/booking.dart';
import '../../../core/models/message.dart';
import '../../../core/models/model_helpers.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_fields.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/async_states.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../bookings/presentation/bookings_providers.dart';
import 'messages_providers.dart';

class MessagesPage extends ConsumerStatefulWidget {
  const MessagesPage({super.key});

  @override
  ConsumerState<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends ConsumerState<MessagesPage> {
  Future<void> _refresh() async {
    ref.invalidate(messageThreadsProvider);
    try {
      await ref.read(messageThreadsProvider.future);
    } on Object {
      // The provider's error builder renders the localized failure state.
      return;
    }
  }

  Future<void> _openNewThreadSheet(AppLocalizations l10n) async {
    await showAppBottomSheet<void>(
      context,
      title: l10n.messagesNewThread,
      child: _NewThreadSheet(onCreated: (id) => context.push('/messages/$id')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final threadsAsync = ref.watch(messageThreadsProvider);
    final unread = ref.watch(unreadMessagesProvider);
    final connectivity = ref.watch(isOnlineProvider);

    return Scaffold(
      appBar: AppBar(
        title: unread > 0
            ? Badge.count(count: unread, child: Text(l10n.messagesTitle))
            : Text(l10n.messagesTitle),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: <Widget>[
            if (connectivity.value == false)
              SliverToBoxAdapter(
                child: OfflineBanner(message: l10n.offlineMessage),
              ),
            SliverPadding(
              padding: AppSpacing.screenPadding,
              sliver: threadsAsync.when(
                loading: () => const SliverToBoxAdapter(child: LoadingList()),
                error: (error, stack) => SliverErrorView(
                  message: _localizedError(error, l10n),
                  onRetry: _refresh,
                  retryLabel: l10n.retry,
                ),
                data: (threads) {
                  if (threads.isEmpty) {
                    return SliverEmptyView(
                      icon: Icons.chat_bubble_outline,
                      title: l10n.messagesNoThreads,
                      message: l10n.messagesNoThreadsBody,
                      action: PrimaryButton(
                        label: l10n.messagesNewThread,
                        icon: Icons.add_rounded,
                        onPressed: () => _openNewThreadSheet(l10n),
                      ),
                    );
                  }
                  return SliverList.builder(
                    itemCount: threads.length,
                    itemBuilder: (context, index) =>
                        _ThreadTile(thread: threads[index], l10n: l10n),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openNewThreadSheet(l10n),
        tooltip: l10n.messagesNewThread,
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}

class _ThreadTile extends StatelessWidget {
  const _ThreadTile({required this.thread, required this.l10n});

  final MessageThread thread;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hospital = thread.hospital?.name.trim() ?? '';
    final subject = thread.subject.trim();
    final backIcon = Directionality.of(context) == TextDirection.rtl
        ? Icons.chevron_left
        : Icons.chevron_right;

    return Card(
      margin: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
      child: ListTile(
        onTap: () => context.push('/messages/${thread.id}'),
        title: Text(
          subject.isEmpty ? l10n.messagesTitle : subject,
          style: theme.textTheme.titleMedium,
        ),
        subtitle: Padding(
          padding: const EdgeInsetsDirectional.only(top: AppSpacing.xs),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  hospital.isEmpty ? l10n.bookingHospital : hospital,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ),
              if (thread.lastMessageAt != null) ...<Widget>[
                const SizedBox(width: AppSpacing.sm),
                Text(
                  _formatTime(thread.lastMessageAt, l10n),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
        trailing: thread.hasUnread
            ? Chip(
                label: Text(l10n.messagesUnread(thread.unreadCount)),
                visualDensity: VisualDensity.compact,
              )
            : Icon(backIcon, size: 18),
      ),
    );
  }
}

class _NewThreadSheet extends ConsumerStatefulWidget {
  const _NewThreadSheet({required this.onCreated});

  final ValueChanged<int> onCreated;

  @override
  ConsumerState<_NewThreadSheet> createState() => _NewThreadSheetState();
}

class _NewThreadSheetState extends ConsumerState<_NewThreadSheet> {
  final TextEditingController _subject = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _subject.dispose();
    super.dispose();
  }

  Future<void> _create(Booking booking, AppLocalizations l10n) async {
    if (_submitting) return;
    setState(() => _submitting = true);
    try {
      final thread = await ref
          .read(messagesRepositoryProvider)
          .createThread(bookingId: booking.id, subject: _subject.text.trim());
      if (!mounted) return;
      Navigator.of(context).pop();
      widget.onCreated(thread.id);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_localizedError(error, l10n))));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final bookingsAsync = ref.watch(bookingsProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppTextField(
          label: l10n.messagesSubject,
          controller: _subject,
          prefixIcon: Icons.subject_rounded,
          enabled: !_submitting,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(l10n.messagesSelectBooking, style: theme.textTheme.titleSmall),
        const SizedBox(height: AppSpacing.sm),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 320),
          child: bookingsAsync.when(
            loading: () => LoadingView(message: l10n.loading),
            error: (error, stack) => ErrorView(
              message: _localizedError(error, l10n),
              onRetry: () => ref.invalidate(bookingsProvider),
              retryLabel: l10n.retry,
            ),
            data: (page) {
              if (page.items.isEmpty) {
                return EmptyView(
                  icon: Icons.calendar_month_outlined,
                  title: l10n.bookingNoBookings,
                  message: l10n.bookingNoBookingsBody,
                );
              }
              return ListView.separated(
                shrinkWrap: true,
                itemCount: page.items.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final booking = page.items[index];
                  final hospital = booking.hospital?.name.trim() ?? '';
                  final reference = booking.bookingReference.trim();
                  return ListTile(
                    enabled: !_submitting,
                    onTap: () => _create(booking, l10n),
                    title: Text(
                      reference.isEmpty ? l10n.bookingReference : reference,
                    ),
                    subtitle: Text(
                      hospital.isEmpty ? l10n.bookingHospital : hospital,
                    ),
                    trailing: _submitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : null,
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

String _formatTime(DateTime? value, AppLocalizations l10n) {
  if (value == null) return '';
  final now = DateTime.now();
  final isToday =
      value.year == now.year &&
      value.month == now.month &&
      value.day == now.day;
  if (isToday) {
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '${l10n.today} $hour:$minute';
  }
  return formatDateOnly(value) ?? '';
}

String _localizedError(Object? error, AppLocalizations l10n) {
  if (error is! ApiFailure) return l10n.errorGeneric;
  if (error.fieldErrors.isNotEmpty) return l10n.errorValidation;
  return switch (error.kind) {
    FailureKind.network => l10n.offlineMessage,
    FailureKind.timeout => l10n.errorTimeout,
    FailureKind.unauthorized => l10n.errorUnauthorized,
    FailureKind.forbidden => l10n.errorForbidden,
    FailureKind.notFound => l10n.errorNotFound,
    FailureKind.conflict => l10n.errorConflict,
    FailureKind.validation => l10n.errorValidation,
    FailureKind.rateLimited => l10n.errorTooManyRequests,
    FailureKind.server => l10n.errorServer,
    FailureKind.cancelled => l10n.errorGeneric,
    FailureKind.unknown => l10n.errorGeneric,
  };
}
