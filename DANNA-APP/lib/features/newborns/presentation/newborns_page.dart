// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/newborn.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/async_states.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'newborns_providers.dart';

/// Lists the current user's baby profiles with add, edit and delete actions.
class NewbornsPage extends ConsumerStatefulWidget {
  const NewbornsPage({super.key});

  @override
  ConsumerState<NewbornsPage> createState() => _NewbornsPageState();
}

class _NewbornsPageState extends ConsumerState<NewbornsPage> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final newbornsAsync = ref.watch(newbornsProvider);
    final connectivity = ref.watch(isOnlineProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.newbornTitle)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/newborn/new'),
        tooltip: l10n.newbornAdd,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: <Widget>[
          if (connectivity.value == false)
            OfflineBanner(message: l10n.offlineMessage),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _refresh(ref),
              child: newbornsAsync.when(
                loading: () => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.xl,
                  ),
                  children: const <Widget>[LoadingList()],
                ),
                error: (error, _) => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.xl,
                  ),
                  children: <Widget>[
                    ErrorView(
                      message: _localizedError(error, l10n),
                      retryLabel: l10n.retry,
                      onRetry: () => ref.invalidate(newbornsProvider),
                    ),
                  ],
                ),
                data: (newborns) {
                  if (newborns.isEmpty) {
                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        AppSpacing.lg,
                        AppSpacing.lg,
                        AppSpacing.lg,
                        AppSpacing.xl,
                      ),
                      children: <Widget>[
                        EmptyView(
                          icon: Icons.child_care_outlined,
                          title: l10n.newbornNoNewborns,
                          message: l10n.newbornNoNewbornsBody,
                          action: SecondaryButton(
                            label: l10n.newbornAdd,
                            icon: Icons.add,
                            onPressed: () => context.go('/newborn/new'),
                          ),
                        ),
                      ],
                    );
                  }
                  return ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.lg,
                      AppSpacing.lg,
                      AppSpacing.lg,
                      AppSpacing.xxl,
                    ),
                    itemCount: newborns.length,
                    itemBuilder: (context, index) {
                      final newborn = newborns[index];
                      return _NewbornCard(
                        newborn: newborn,
                        onEdit: () => context.go('/newborn/${newborn.id}'),
                        onDelete: () => _confirmDelete(context, ref, newborn),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(newbornsProvider);
    try {
      await ref.read(newbornsProvider.future);
    } on Object {
      // The provider's error builder renders the localized failure state.
      return;
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Newborn newborn,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.newbornDeleteConfirm),
        content: Text(l10n.newbornDeleteConfirmBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.newbornDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      await ref.read(newbornsRepositoryProvider).delete(newborn.id);
      if (!context.mounted) return;
      ref.invalidate(newbornsProvider);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.newbornDeleted)));
    } on ApiFailure catch (error) {
      if (!context.mounted) return;
      final message = error.kind == FailureKind.conflict
          ? l10n.newbornCannotDelete
          : _localizedError(error, l10n);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
    }
  }
}

class _NewbornCard extends StatelessWidget {
  const _NewbornCard({
    required this.newborn,
    required this.onEdit,
    required this.onDelete,
  });

  final Newborn newborn;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final name = newborn.fullName.trim().isEmpty
        ? l10n.newbornTitle
        : newborn.fullName.trim();
    final date = newborn.dateOfBirth;
    final gender = _genderLabel(newborn.gender, l10n);
    final notes = newborn.medicalNotes.trim();

    return Card(
      margin: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Text(
                    name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                IconActionButton(
                  icon: Icons.edit_outlined,
                  tooltip: l10n.edit,
                  onPressed: onEdit,
                ),
                IconActionButton(
                  icon: Icons.delete_outline,
                  tooltip: l10n.newbornDelete,
                  color: theme.colorScheme.error,
                  onPressed: onDelete,
                ),
              ],
            ),
            if (date != null) ...[
              const SizedBox(height: AppSpacing.xs),
              _DetailLine(
                icon: Icons.cake_outlined,
                text: date.toIso8601String().substring(0, 10),
              ),
            ],
            if (gender.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              _DetailLine(icon: Icons.person_outline, text: gender),
            ],
            if (notes.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                notes,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: AppSpacing.xs),
        Expanded(child: Text(text, style: theme.textTheme.bodySmall)),
      ],
    );
  }
}

String _genderLabel(String gender, AppLocalizations l10n) {
  switch (gender.trim().toLowerCase()) {
    case 'male':
      return l10n.male;
    case 'female':
      return l10n.female;
    default:
      return gender.trim();
  }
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
