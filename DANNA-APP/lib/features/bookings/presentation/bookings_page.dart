// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/models/booking.dart';
import '../../../core/models/paginated.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/async_states.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'bookings_providers.dart';

/// The current user's booking requests.
class BookingsPage extends ConsumerWidget {
  const BookingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final bookings = ref.watch(bookingsProvider);
    final connectivity = ref.watch(isOnlineProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.bookingMyBookings)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/booking/new'),
        tooltip: l10n.bookingNew,
        child: const Icon(Icons.add_rounded),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (connectivity.value == false)
              OfflineBanner(message: l10n.offlineMessage),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(bookingsProvider);
                  await ref.read(bookingsProvider.future);
                },
                child: bookings.when(
                  loading: () => ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.lg,
                      AppSpacing.md,
                      AppSpacing.lg,
                      AppSpacing.xl,
                    ),
                    children: const <Widget>[LoadingList()],
                  ),
                  error: (error, _) => ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: <Widget>[
                      ErrorView(
                        message: bookingErrorMessage(error, l10n),
                        retryLabel: l10n.retry,
                        onRetry: () => ref.invalidate(bookingsProvider),
                      ),
                    ],
                  ),
                  data: (page) => _BookingList(page: page, l10n: l10n),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingList extends StatelessWidget {
  const _BookingList({required this.page, required this.l10n});

  final Paginated<Booking> page;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    if (page.items.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: <Widget>[
          EmptyView(
            icon: Icons.event_note_outlined,
            title: l10n.bookingNoBookings,
            message: l10n.bookingNoBookingsBody,
            action: PrimaryButton(
              label: l10n.bookingNew,
              icon: Icons.add_rounded,
              onPressed: () => context.go('/booking/new'),
            ),
          ),
        ],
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
      itemCount: page.items.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) =>
          _BookingTile(booking: page.items[index], l10n: l10n),
    );
  }
}

class _BookingTile extends StatelessWidget {
  const _BookingTile({required this.booking, required this.l10n});

  final Booking booking;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hospital = booking.hospital?.name ?? l10n.bookingHospital;
    final price = booking.estimatedPriceText.isNotEmpty
        ? booking.estimatedPriceText
        : l10n.hospitalPriceUnavailable;
    final date = booking.requestedStartDate;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go('/booking/${booking.id}'),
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
                    child: Text(
                      booking.bookingReference.isNotEmpty
                          ? booking.bookingReference
                          : l10n.bookingReference,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  BookingStatusChip(status: booking.status, l10n: l10n),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              _TileLine(icon: Icons.local_hospital_outlined, text: hospital),
              if (date != null) ...[
                const SizedBox(height: AppSpacing.xs),
                _TileLine(
                  icon: Icons.event_outlined,
                  text: DateFormat.yMMMd(l10n.localeName)
                      .format(date.toLocal()),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              _TileLine(
                icon: Icons.local_offer_outlined,
                text: '${l10n.bookingEstimatedPrice}: $price',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TileLine extends StatelessWidget {
  const _TileLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
        Expanded(
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: AppSpacing.xs),
            child: Text(text, style: theme.textTheme.bodySmall),
          ),
        ),
      ],
    );
  }
}

/// Status chip shared by the bookings list and the booking detail page.
class BookingStatusChip extends StatelessWidget {
  const BookingStatusChip({
    super.key,
    required this.status,
    required this.l10n,
  });

  final BookingStatus status;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = _statusColors(status);
    return Chip(
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      labelPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      backgroundColor: colors.background,
      side: BorderSide(color: colors.foreground.withValues(alpha: 0.35)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      label: Text(
        bookingStatusLabel(status, l10n),
        style: theme.textTheme.labelMedium?.copyWith(
          color: colors.foreground,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

String bookingStatusLabel(BookingStatus status, AppLocalizations l10n) =>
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

({Color foreground, Color background}) _statusColors(BookingStatus status) =>
    switch (status) {
      BookingStatus.pendingReview ||
      BookingStatus.additionalInformationRequired => (
        foreground: AppColors.warning,
        background: AppColors.warningSoft,
      ),
      BookingStatus.accepted || BookingStatus.confirmed => (
        foreground: AppColors.success,
        background: AppColors.successSoft,
      ),
      BookingStatus.rejected || BookingStatus.cancelled => (
        foreground: AppColors.danger,
        background: AppColors.dangerSoft,
      ),
      BookingStatus.completed => (
        foreground: AppColors.primary,
        background: AppColors.primarySoft,
      ),
      BookingStatus.unknown => (
        foreground: AppColors.gray500,
        background: AppColors.gray100,
      ),
    };
