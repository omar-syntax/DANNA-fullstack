// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:danna_app/core/models/message.dart';
import 'package:danna_app/core/network/api_failure.dart';
import 'package:danna_app/core/providers/core_providers.dart';
import 'package:danna_app/core/theme/app_spacing.dart';
import 'package:danna_app/core/widgets/app_fields.dart';
import 'package:danna_app/core/widgets/async_states.dart';
import 'package:danna_app/l10n/generated/app_localizations.dart';

import 'messages_providers.dart';

class ThreadPage extends ConsumerStatefulWidget {
  const ThreadPage({super.key, required this.threadId});

  final int threadId;

  @override
  ConsumerState<ThreadPage> createState() => _ThreadPageState();
}

class _ThreadPageState extends ConsumerState<ThreadPage> {
  final TextEditingController _controller = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/messages');
    }
  }

  void _refreshDetail() {
    ref.invalidate(threadDetailProvider(widget.threadId));
  }

  Future<void> _send(AppLocalizations l10n) async {
    final body = _controller.text.trim();
    if (body.isEmpty || _sending) return;

    setState(() => _sending = true);
    try {
      final repository = ref.read(messagesRepositoryProvider);
      await repository.send(widget.threadId, body);
      _controller.clear();
      ref.invalidate(threadDetailProvider(widget.threadId));
      ref.invalidate(messageThreadsProvider);

      await repository.markRead(widget.threadId);
      ref.invalidate(threadDetailProvider(widget.threadId));
      ref.invalidate(messageThreadsProvider);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_localizedError(error, l10n))));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final detailAsync = ref.watch(threadDetailProvider(widget.threadId));
    final connectivity = ref.watch(isOnlineProvider);
    final subject = detailAsync.value?.thread.subject.trim() ?? '';

    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go('/messages');
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: _goBack,
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            icon: const Icon(Icons.arrow_back),
          ),
          title: Text(
            subject.isEmpty ? l10n.messagesTitle : subject,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      body: SafeArea(
        top: false,
        child: Column(
          children: <Widget>[
            if (connectivity.value == false)
              OfflineBanner(message: l10n.offlineMessage),
            Expanded(
              child: detailAsync.when(
                loading: () => const LoadingView(),
                error: (error, stack) => ErrorView(
                  message: _localizedError(error, l10n),
                  onRetry: _refreshDetail,
                  retryLabel: l10n.retry,
                ),
                data: (detail) {
                  if (detail.messages.isEmpty) {
                    return EmptyView(
                      icon: Icons.chat_bubble_outline,
                      title: l10n.messagesEmptyThread,
                      message: l10n.messagesReplyFromHospital,
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.lg,
                      AppSpacing.lg,
                      AppSpacing.lg,
                      AppSpacing.md,
                    ),
                    itemCount: detail.messages.length,
                    itemBuilder: (context, index) => _MessageBubble(
                      message: detail.messages[index],
                      l10n: l10n,
                    ),
                  );
                },
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                border: Border(
                  top: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
              ),
              padding: EdgeInsetsDirectional.only(
                start: AppSpacing.lg,
                end: AppSpacing.lg,
                top: AppSpacing.md,
                bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.md,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Expanded(
                    child: AppTextField(
                      label: l10n.messagesBody,
                      controller: _controller,
                      prefixIcon: Icons.edit_outlined,
                      maxLines: 2,
                      enabled: !_sending,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  FilledButton.icon(
                    onPressed: _sending ? null : () => _send(l10n),
                    icon: _sending
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: theme.colorScheme.onPrimary,
                            ),
                          )
                        : const Icon(Icons.send_rounded, size: 18),
                    label: Text(l10n.send),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message, required this.l10n});

  final ChatMessage message;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mine = message.senderRole == SenderRole.patient;
    final isSystem = message.senderRole == SenderRole.system;
    final alignment = isSystem
        ? AlignmentDirectional.center
        : mine
        ? AlignmentDirectional.centerEnd
        : AlignmentDirectional.centerStart;
    final background = isSystem
        ? theme.colorScheme.surfaceContainerHighest
        : mine
        ? theme.colorScheme.primaryContainer
        : theme.colorScheme.surfaceContainerLow;
    final foreground = mine
        ? theme.colorScheme.onPrimaryContainer
        : theme.colorScheme.onSurface;

    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Container(
          margin: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: mine
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                message.body,
                textAlign: TextAlign.start,
                style: theme.textTheme.bodyMedium?.copyWith(color: foreground),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                _formatTime(message.createdAt, l10n),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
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
  return '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';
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
