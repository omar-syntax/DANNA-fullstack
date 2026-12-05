// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/models/booking.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/async_states.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'bookings_page.dart';
import 'bookings_providers.dart';

/// Full details of a single booking request.
class BookingDetailPage extends ConsumerWidget {
  const BookingDetailPage({super.key, required this.bookingId});

  final int bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final detail = ref.watch(bookingDetailProvider(bookingId));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.bookingDetail)),
      body: detail.when(
        loading: () => LoadingView(message: l10n.loading),
        error: (error, _) => ErrorView(
          message: bookingErrorMessage(error, l10n),
          retryLabel: l10n.retry,
          onRetry: () => ref.invalidate(bookingDetailProvider(bookingId)),
        ),
        data: (booking) =>
            _BookingDetailBody(booking: booking, bookingId: bookingId),
      ),
    );
  }
}

class _BookingDetailBody extends ConsumerStatefulWidget {
  const _BookingDetailBody({required this.booking, required this.bookingId});

  final Booking booking;
  final int bookingId;

  @override
  ConsumerState<_BookingDetailBody> createState() => _BookingDetailBodyState();
}

class _BookingDetailBodyState extends ConsumerState<_BookingDetailBody> {
  bool _cancelling = false;

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _copyReference() async {
    final l10n = AppLocalizations.of(context);
    final reference = widget.booking.bookingReference;
    if (reference.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: reference));
    _showMessage(l10n.success);
  }

  Future<void> _confirmCancel() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.bookingCancelConfirm),
        content: Text(l10n.bookingCancelConfirmBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _cancelling = true);
    try {
      await ref.read(bookingsRepositoryProvider).cancel(widget.bookingId);
      if (!mounted) return;
      ref.invalidate(bookingsProvider);
      ref.invalidate(bookingDetailProvider(widget.bookingId));
      _showMessage(l10n.bookingCancelled);
    } on Object catch (error) {
      _showMessage(bookingErrorMessage(error, l10n));
    } finally {
      if (mounted) setState(() => _cancelling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final booking = widget.booking;
    final documents = booking.documents;
    final reason = booking.reasonText;

    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      children: <Widget>[
        Card(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            l10n.bookingReference,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            booking.bookingReference,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconActionButton(
                      icon: Icons.copy_all_rounded,
                      tooltip: l10n.bookingReference,
                      onPressed: _copyReference,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                BookingStatusChip(status: booking.status, l10n: l10n),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _Section(
          title: l10n.bookingDetail,
          child: _InfoCard(
            rows: <({String label, String value})>[
              (
                label: l10n.bookingHospital,
                value: booking.hospital?.name ?? l10n.noData,
              ),
              (
                label: l10n.bookingUnit,
                value: booking.incubatorUnit?.name ?? l10n.noData,
              ),
              (
                label: l10n.bookingNewborn,
                value: booking.newborn?.name ?? l10n.noData,
              ),
              (
                label: l10n.bookingQuantity,
                value: booking.requestedQuantity.toString(),
              ),
              if (booking.requestedStartDate != null)
                (
                  label: l10n.bookingStartDate,
                  value: DateFormat.yMMMd(l10n.localeName)
                      .format(booking.requestedStartDate!.toLocal()),
                ),
              if (booking.requestedEndDate != null)
                (
                  label: l10n.bookingEndDate,
                  value: DateFormat.yMMMd(l10n.localeName)
                      .format(booking.requestedEndDate!.toLocal()),
                ),
              (
                label: l10n.bookingEstimatedPrice,
                value: booking.estimatedPriceText.isNotEmpty
                    ? booking.estimatedPriceText
                    : l10n.hospitalPriceUnavailable,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _Section(
          title: l10n.bookingGuardianName,
          child: _InfoCard(
            rows: <({String label, String value})>[
              (label: l10n.bookingGuardianName, value: booking.guardianName),
              (label: l10n.bookingGuardianPhone, value: booking.guardianPhone),
              (
                label: l10n.bookingRelationship,
                value: booking.guardianRelationship,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _Section(
          title: l10n.bookingMedicalInfo,
          child: _InfoCard(
            rows: <({String label, String value})>[
              (
                label: l10n.bookingMedicalInfo,
                value: booking.medicalInformation,
              ),
              (
                label: l10n.bookingCareDetails,
                value: booking.requiredCareDetails,
              ),
              (
                label: l10n.bookingCurrentLocation,
                value: booking.currentLocation,
              ),
            ],
          ),
        ),
        if (reason.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          _Section(
            title: l10n.bookingReason,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(reason, style: theme.textTheme.bodyMedium),
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        _Section(
          title: l10n.bookingTimeline,
          child: _Timeline(entries: booking.statusHistory, l10n: l10n),
        ),
        const SizedBox(height: AppSpacing.lg),
        _Section(
          title: l10n.bookingDocuments,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: documents.isEmpty
                      ? Text(
                          l10n.bookingNoDocuments,
                          style: theme.textTheme.bodyMedium,
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            for (final document in documents.take(3))
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  bottom: AppSpacing.xs,
                                ),
                                child: Text(
                                  document.fileName,
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SecondaryButton(
                label: l10n.bookingDocuments,
                icon: Icons.folder_open_outlined,
                onPressed: () =>
                    context.go('/booking/${widget.bookingId}/documents'),
              ),
            ],
          ),
        ),
        if (booking.status.isOpen) ...[
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton.icon(
            onPressed: _cancelling ? null : _confirmCancel,
            icon: const Icon(Icons.cancel_outlined, size: 18),
            label: Text(l10n.bookingCancel),
            style: OutlinedButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
              minimumSize: const Size(0, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsetsDirectional.only(
            start: AppSpacing.xs,
            bottom: AppSpacing.sm,
          ),
          child: Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.rows});

  final List<({String label, String value})> rows;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.sm,
        ),
        child: Column(
          children: <Widget>[
            for (var i = 0; i < rows.length; i++) ...[
              _InfoRow(label: rows[i].label, value: rows[i].value),
              if (i != rows.length - 1) const Divider(height: 1),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(value, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.entries, required this.l10n});

  final List<BookingStatusEntry> entries;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Text(
            l10n.noData,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.sm,
        ),
        child: Column(
          children: <Widget>[
            for (var i = 0; i < entries.length; i++) ...[
              _TimelineEntry(entry: entries[i], l10n: l10n),
              if (i != entries.length - 1) const Divider(height: 1),
            ],
          ],
        ),
      ),
    );
  }
}

class _TimelineEntry extends StatelessWidget {
  const _TimelineEntry({required this.entry, required this.l10n});

  final BookingStatusEntry entry;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reason = entry.reason;
    final createdAt = entry.createdAt;
    final fromStatus = entry.fromStatus;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.circle, size: 10, color: theme.colorScheme.primary),
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    bookingStatusLabel(entry.toStatus, l10n),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (fromStatus != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      bookingStatusLabel(fromStatus, l10n),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  if (reason != null && reason.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(reason, style: theme.textTheme.bodySmall),
                  ],
                  if (createdAt != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      DateFormat.yMMMd(l10n.localeName)
                          .add_Hm()
                          .format(createdAt.toLocal()),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
