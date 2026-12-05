import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:url_launcher/url_launcher.dart';

import 'package:danna_app/core/models/hospital.dart';
import 'package:danna_app/core/network/api_error_text.dart';
import 'package:danna_app/core/theme/app_colors.dart';
import 'package:danna_app/core/theme/app_decorations.dart';
import 'package:danna_app/core/theme/app_spacing.dart';
import 'package:danna_app/core/utils/geo.dart';
import 'package:danna_app/core/widgets/app_buttons.dart';
import 'package:danna_app/core/widgets/app_sheet.dart';
import 'package:danna_app/core/widgets/async_states.dart';
import 'package:danna_app/core/widgets/availability_badge.dart';
import 'package:danna_app/core/widgets/glass_container.dart';
import 'package:danna_app/core/widgets/loading_widget.dart';
import 'package:danna_app/l10n/generated/app_localizations.dart';

import '../../nearby/presentation/location_providers.dart';
import 'hospital_map_actions.dart';
import 'hospitals_providers.dart';
import 'saved_hospitals_providers.dart';

/// Full hospital profile: cover, reported availability, description, units
/// and prices, equipment chips, services, doctors, contact, location, reviews
/// and a persistent contact / booking action bar.
class HospitalDetailPage extends ConsumerWidget {
  const HospitalDetailPage({super.key, required this.hospitalId});

  final int hospitalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final detail = ref.watch(hospitalDetailProvider(hospitalId));

    return detail.when(
      loading: () =>
          _DetailMessagePage(child: LoadingWidget(message: l10n.loading)),
      error: (error, _) => _DetailMessagePage(
        child: ErrorView(
          message: localizedApiError(error, l10n),
          retryLabel: l10n.retry,
          onRetry: () => unawaited(
            ref.read(hospitalDetailProvider(hospitalId).notifier).refresh(),
          ),
        ),
      ),
      data: (hospital) => _HospitalDetailView(hospital: hospital),
    );
  }
}

class _DetailMessagePage extends StatelessWidget {
  const _DetailMessagePage({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: <Widget>[
            Positioned.fill(child: child),
            PositionedDirectional(
              top: AppSpacing.sm,
              start: AppSpacing.md,
              child: GlassIconButton(
                icon: _backIcon(context),
                tooltip: AppLocalizations.of(context).back,
                onPressed: () => _goBack(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HospitalDetailView extends ConsumerStatefulWidget {
  const _HospitalDetailView({required this.hospital});

  final HospitalSummary hospital;

  @override
  ConsumerState<_HospitalDetailView> createState() =>
      _HospitalDetailViewState();
}

class _HospitalDetailViewState extends ConsumerState<_HospitalDetailView> {
  Future<void> _toggleSaved(HospitalSummary hospital) async {
    await ref.read(savedHospitalsProvider.notifier).toggle(hospital);
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final saved = ref
        .read(savedHospitalsProvider)
        .any((item) => item.id == hospital.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(saved ? l10n.hospitalSaved : l10n.hospitalRemoved),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _openContactSheet(HospitalSummary hospital) async {
    final l10n = AppLocalizations.of(context);
    final entries = <_ContactEntry>[
      if (hospital.phone.trim().isNotEmpty)
        _ContactEntry(
          icon: Icons.call_outlined,
          label: l10n.hospitalCall,
          value: hospital.phone.trim(),
          onTap: () =>
              unawaited(_launchLink(context, hospital.phone, scheme: 'tel')),
        ),
      if (hospital.contactEmail.trim().isNotEmpty)
        _ContactEntry(
          icon: Icons.mail_outline_rounded,
          label: l10n.email,
          value: hospital.contactEmail.trim(),
          onTap: () => unawaited(
            _launchLink(context, hospital.contactEmail, scheme: 'mailto'),
          ),
        ),
      if (hospital.websiteUrl.trim().isNotEmpty)
        _ContactEntry(
          icon: Icons.language_rounded,
          label: l10n.hospitalWebsite,
          value: hospital.websiteUrl.trim(),
          onTap: () => unawaited(_launchLink(context, hospital.websiteUrl)),
        ),
      if (hospitalDirectionsUri(hospital) != null)
        _ContactEntry(
          icon: Icons.near_me_rounded,
          label: l10n.hospitalDirections,
          value: hospital.address.trim().isEmpty
              ? l10n.hospitalLocation
              : hospital.address.trim(),
          onTap: () =>
              unawaited(_launchUri(context, hospitalDirectionsUri(hospital)!)),
        ),
    ];

    if (entries.isEmpty) {
      _showMessage(l10n.noData);
      return;
    }

    await showAppBottomSheet<void>(
      context,
      title: l10n.hospitalContact,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (final entry in entries)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(entry.icon, size: 20, color: AppColors.primary),
              ),
              title: Text(entry.label),
              subtitle: Text(
                entry.value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(
                Icons.open_in_new_rounded,
                size: 16,
                color: AppColors.gray400,
              ),
              onTap: () {
                Navigator.of(context).pop();
                entry.onTap();
              },
            ),
        ],
      ),
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _book(HospitalSummary hospital) {
    final units = hospital.incubatorUnits;
    IncubatorUnit? chosen;
    for (final unit in units) {
      if (unit.availableCapacity > 0) {
        chosen = unit;
        break;
      }
    }
    chosen ??= units.isEmpty ? null : units.first;
    final unitId = chosen?.id ?? 0;
    context.push('/booking/new?hospitalId=${hospital.id}&unitId=$unitId');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hospital = widget.hospital;
    final saved = ref
        .watch(savedHospitalsProvider)
        .any((item) => item.id == hospital.id);
    final location = ref.watch(currentLocationProvider).location;
    final distance = location != null && hospital.hasCoordinates
        ? Geo.distanceKm(
            location.latitude,
            location.longitude,
            hospital.latitude!,
            hospital.longitude!,
          )
        : null;
    final hasContact =
        hospital.phone.trim().isNotEmpty ||
        hospital.contactEmail.trim().isNotEmpty ||
        hospital.websiteUrl.trim().isNotEmpty ||
        hospitalDirectionsUri(hospital) != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: <Widget>[
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            stretch: true,
            backgroundColor: AppColors.navy,
            foregroundColor: Colors.white,
            automaticallyImplyLeading: false,
            leadingWidth: 64,
            leading: Padding(
              padding: const EdgeInsetsDirectional.only(
                start: 8,
                top: 6,
                bottom: 6,
              ),
              child: GlassIconButton(
                icon: _backIcon(context),
                tooltip: l10n.back,
                onPressed: () => _goBack(context),
              ),
            ),
            actions: <Widget>[
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  end: 10,
                  top: 6,
                  bottom: 6,
                ),
                child: GlassIconButton(
                  icon: saved
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  tooltip: saved ? l10n.hospitalSaved : l10n.hospitalSave,
                  foreground: saved ? AppColors.danger : AppColors.navy,
                  onPressed: () => unawaited(_toggleSaved(hospital)),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: _CoverImage(url: hospital.displayImageUrl),
            ),
          ),
          SliverToBoxAdapter(
            child: _HeaderCard(hospital: hospital, distanceKm: distance),
          ),
          SliverToBoxAdapter(
            child: _WarningCard(text: l10n.hospitalReportedWarning),
          ),
          SliverToBoxAdapter(
            child: _DetailSection(
              title: l10n.hospitalOverview,
              child: _DetailCard(
                child: Text(
                  hospital.overview.trim().isNotEmpty
                      ? hospital.overview.trim()
                      : hospital.shortDescription.trim().isNotEmpty
                      ? hospital.shortDescription.trim()
                      : l10n.hospitalNoDescription,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: AppColors.onSurfaceMuted, height: 1.6),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(child: _NurserySection(hospital: hospital)),
          SliverToBoxAdapter(child: _UnitsSection(hospital: hospital)),
          SliverToBoxAdapter(
            child: _EquipmentSection(items: hospital.equipment),
          ),
          SliverToBoxAdapter(
            child: _ServicesSection(services: hospital.medicalServices),
          ),
          SliverToBoxAdapter(child: _DoctorsSection(doctors: hospital.doctors)),
          SliverToBoxAdapter(child: _ContactSection(hospital: hospital)),
          SliverToBoxAdapter(child: _LocationSection(hospital: hospital)),
          SliverToBoxAdapter(
            child: _ReviewsSection(
              rating: hospital.rating,
              reviewCount: hospital.reviewCount,
              reviews: hospital.reviews,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
        ],
      ),
      bottomNavigationBar: _BottomActionBar(
        hasContact: hasContact,
        onContact: () => unawaited(_openContactSheet(hospital)),
        onBook: () => _book(hospital),
      ),
    );
  }
}

IconData _backIcon(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl
    ? Icons.arrow_forward_rounded
    : Icons.arrow_back_rounded;

void _goBack(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go('/');
  }
}

class _ContactEntry {
  const _ContactEntry({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;
}

class _CoverImage extends StatelessWidget {
  const _CoverImage({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      decoration: const BoxDecoration(gradient: AppColors.deepGradient),
      child: Center(
        child: Icon(
          Icons.local_hospital_rounded,
          size: 72,
          color: Colors.white.withValues(alpha: 0.9),
        ),
      ),
    );

    final imageUrl = url;
    if (imageUrl == null || imageUrl.isEmpty) return fallback;

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        CachedNetworkImage(
          imageUrl: imageUrl,
          fit: BoxFit.cover,
          memCacheWidth: 1200,
          placeholder: (context, url) => fallback,
          errorWidget: (context, url, error) => fallback,
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                AppColors.navy.withValues(alpha: 0.34),
                Colors.transparent,
                AppColors.navy.withValues(alpha: 0.42),
              ],
              stops: const <double>[0, 0.5, 1],
            ),
          ),
        ),
      ],
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.hospital, required this.distanceKm});

  final HospitalSummary hospital;
  final double? distanceKm;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final location = hospital.locationLabel;
    final address = hospital.address.trim();
    final updated = hospital.latestAvailabilityUpdatedAt;

    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        0,
      ),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: AppDecorations.card(radius: AppSpacing.radiusXl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Text(
                  hospital.name,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w800,
                    fontSize: 23,
                    height: 1.25,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              AvailabilityBadge(hospital: hospital),
            ],
          ),
          if (address.isNotEmpty || location.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(
                  Icons.location_on_rounded,
                  size: 17,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    address.isNotEmpty && location.isNotEmpty
                        ? '$address · $location'
                        : address.isNotEmpty
                        ? address
                        : location,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.onSurfaceMuted,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              if (hospital.rating != null)
                _Pill(
                  icon: Icons.star_rounded,
                  iconColor: AppColors.gold,
                  label:
                      hospital.reviewCount != null && hospital.reviewCount! > 0
                      ? '${hospital.rating!.toStringAsFixed(1)} '
                            '(${hospital.reviewCount})'
                      : hospital.rating!.toStringAsFixed(1),
                  color: AppColors.navy,
                  background: AppColors.goldSoft,
                  border: AppColors.gold.withValues(alpha: 0.35),
                ),
              if (distanceKm != null)
                _Pill(
                  icon: Icons.near_me_rounded,
                  iconColor: AppColors.primary,
                  label: l10n.hospitalDistanceAway(Geo.formatKm(distanceKm!)),
                  color: AppColors.primaryDeep,
                  background: AppColors.accentSoft,
                  border: AppColors.accent.withValues(alpha: 0.35),
                ),
              if (hospital.workingHours.trim().isNotEmpty)
                _Pill(
                  icon: Icons.schedule_rounded,
                  iconColor: AppColors.info,
                  label: hospital.workingHours.trim(),
                  color: AppColors.info,
                  background: AppColors.infoSoft,
                  border: AppColors.info.withValues(alpha: 0.25),
                ),
            ],
          ),
          if (hospital.shortDescription.trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Text(
              hospital.shortDescription.trim(),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.onSurfaceMuted,
                height: 1.55,
              ),
            ),
          ],
          if (updated != null) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: <Widget>[
                const Icon(
                  Icons.update_rounded,
                  size: 14,
                  color: AppColors.gray400,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    l10n.hospitalUpdated(
                      DateFormat.yMMMd(l10n.localeName)
                          .add_Hm()
                          .format(updated.toLocal()),
                    ),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.gray500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _WarningCard extends StatelessWidget {
  const _WarningCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        0,
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.goldSoft,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.55)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(
            Icons.verified_user_outlined,
            size: 19,
            color: AppColors.warning,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.warning,
                height: 1.55,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.lg,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  gradient: AppColors.tealGradient,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.navy,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: AppDecorations.card(radius: AppSpacing.radiusLg),
      child: child,
    );
  }
}

class _NurserySection extends StatelessWidget {
  const _NurserySection({required this.hospital});

  final HospitalSummary hospital;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final total = hospital.totalCapacity;
    final available = hospital.availableCapacity;
    final updated = hospital.latestAvailabilityUpdatedAt;

    return _DetailSection(
      title: l10n.hospitalNursery,
      child: _DetailCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.crib_rounded,
                    size: 21,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    l10n.hospitalAvailabilityNote,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.onSurfaceMuted,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                AvailabilityBadge(hospital: hospital, compact: true),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: <Widget>[
                Expanded(
                  child: _NurseryStat(
                    value: '$available',
                    label: l10n.hospitalNurseryAvailable,
                    color: available > 0
                        ? AppColors.success
                        : AppColors.warning,
                  ),
                ),
                Container(width: 1, height: 44, color: AppColors.border),
                Expanded(
                  child: _NurseryStat(
                    value: '$total',
                    label: l10n.hospitalTotalBedsLabel,
                    color: AppColors.navy,
                  ),
                ),
              ],
            ),
            if (total > 0) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              ClipRRect(
                borderRadius: BorderRadius.circular(100),
                child: LinearProgressIndicator(
                  value: (available / total).clamp(0, 1),
                  minHeight: 7,
                  backgroundColor: AppColors.gray100,
                  color: available > 0 ? AppColors.success : AppColors.warning,
                ),
              ),
            ],
            if (updated != null) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.hospitalUpdated(
                  DateFormat.yMMMd(l10n.localeName)
                      .add_Hm()
                      .format(updated.toLocal()),
                ),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.gray500,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NurseryStat extends StatelessWidget {
  const _NurseryStat({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: <Widget>[
        Text(
          value,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(
            color: AppColors.onSurfaceMuted,
          ),
        ),
      ],
    );
  }
}

class _UnitsSection extends StatelessWidget {
  const _UnitsSection({required this.hospital});

  final HospitalSummary hospital;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final units = hospital.incubatorUnits;
    final showPerUnitCta = units.length > 1;

    return _DetailSection(
      title: l10n.hospitalUnits,
      child: units.isEmpty
          ? _EmptySection(
              icon: Icons.crib_outlined,
              title: l10n.hospitalNoUnits,
              message: l10n.hospitalAvailabilityNote,
            )
          : Column(
              children: <Widget>[
                for (var i = 0; i < units.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(height: AppSpacing.sm),
                  _UnitCard(
                    unit: units[i],
                    hospitalId: hospital.id,
                    showBookingButton: showPerUnitCta,
                  ),
                ],
              ],
            ),
    );
  }
}

class _UnitCard extends StatelessWidget {
  const _UnitCard({
    required this.unit,
    required this.hospitalId,
    required this.showBookingButton,
  });

  final IncubatorUnit unit;
  final int hospitalId;
  final bool showBookingButton;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final updated = unit.availabilityUpdatedAt;
    final price = unit.price > 0
        ? _formatPrice(unit.price, l10n.localeName)
        : l10n.hospitalPriceUnavailable;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Text(
                  unit.name.isEmpty ? l10n.hospitalUnits : unit.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: unit.availableCapacity > 0
                      ? AppColors.successSoft
                      : AppColors.warningSoft,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  '${l10n.hospitalAvailableBeds(unit.availableCapacity)} '
                  '${l10n.availabilityReportedSuffix}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: unit.availableCapacity > 0
                        ? AppColors.success
                        : AppColors.warning,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.hospitalTotalBeds(unit.totalCapacity),
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: <Widget>[
              const Icon(
                Icons.local_offer_outlined,
                size: 15,
                color: AppColors.gray500,
              ),
              const SizedBox(width: 4),
              Text(
                '${l10n.hospitalPrice}: ',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.onSurfaceMuted,
                ),
              ),
              Expanded(
                child: Text(
                  price,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (updated != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.hospitalUpdated(
                DateFormat.yMMMd(l10n.localeName)
                    .add_Hm()
                    .format(updated.toLocal()),
              ),
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.gray500,
              ),
            ),
          ],
          if (unit.images.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            _UnitImages(images: unit.images),
          ],
          if (showBookingButton) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            LayoutBuilder(
              builder: (context, constraints) {
                final narrow = constraints.maxWidth < 270;
                final button = PrimaryButton(
                  label: l10n.hospitalBookingRequest,
                  icon: narrow ? null : Icons.event_available_rounded,
                  width: narrow ? null : double.infinity,
                  onPressed: () => context.push(
                    '/booking/new?hospitalId=$hospitalId&unitId=${unit.id}',
                  ),
                );
                if (!narrow) return button;
                return SizedBox(
                  width: double.infinity,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.center,
                    child: button,
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _UnitImages extends StatelessWidget {
  const _UnitImages({required this.images});

  final List<UnitImage> images;

  @override
  Widget build(BuildContext context) {
    final urls = images
        .map((image) => image.url)
        .where((url) => url.isNotEmpty)
        .toList(growable: false);
    if (urls.isEmpty) return const SizedBox.shrink();

    final placeholder = Container(
      width: 110,
      height: 82,
      color: AppColors.gray100,
    );

    return SizedBox(
      height: 82,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const ClampingScrollPhysics(),
        itemCount: urls.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) => ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          child: CachedNetworkImage(
            imageUrl: urls[index],
            width: 110,
            height: 82,
            fit: BoxFit.cover,
            memCacheWidth: 220,
            placeholder: (context, url) => placeholder,
            errorWidget: (context, url, error) => const Center(
              child: Icon(
                Icons.broken_image_outlined,
                color: AppColors.gray400,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EquipmentSection extends StatelessWidget {
  const _EquipmentSection({required this.items});

  final List<HospitalEquipment> items;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _DetailSection(
      title: l10n.hospitalEquipment,
      child: items.isEmpty
          ? _EmptySection(
              icon: Icons.precision_manufacturing_outlined,
              title: l10n.hospitalNoEquipment,
              message: l10n.hospitalNoEquipmentBody,
            )
          : _DetailCard(
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  for (final item in items) _EquipmentChip(item: item),
                ],
              ),
            ),
    );
  }
}

class _EquipmentChip extends StatelessWidget {
  const _EquipmentChip({required this.item});

  final HospitalEquipment item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(
            Icons.medical_information_outlined,
            size: 16,
            color: AppColors.primaryDeep,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              item.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: AppColors.primaryDeep,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (item.status.isNotEmpty) ...<Widget>[
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                item.status,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.onSurfaceMuted,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ServicesSection extends StatelessWidget {
  const _ServicesSection({required this.services});

  final List<MedicalService> services;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (services.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return _DetailSection(
      title: l10n.hospitalServices,
      child: _DetailCard(
        child: Column(
          children: <Widget>[
            for (var i = 0; i < services.length; i++) ...<Widget>[
              if (i > 0) const Divider(height: AppSpacing.lg),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.medical_services_outlined,
                      size: 17,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          services[i].name,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (services[i].category.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 2),
                          Text(
                            services[i].category,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                        if (services[i]
                            .shortDescription
                            .isNotEmpty) ...<Widget>[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            services[i].shortDescription,
                            style: theme.textTheme.bodySmall?.copyWith(
                              height: 1.45,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DoctorsSection extends StatelessWidget {
  const _DoctorsSection({required this.doctors});

  final List<HospitalDoctor> doctors;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _DetailSection(
      title: l10n.hospitalDoctors,
      child: doctors.isEmpty
          ? _EmptySection(
              icon: Icons.medical_services_outlined,
              title: l10n.hospitalNoDoctors,
              message: l10n.hospitalNoDoctorsBody,
            )
          : Column(
              children: <Widget>[
                for (var i = 0; i < doctors.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(height: AppSpacing.sm),
                  _DoctorCard(doctor: doctors[i]),
                ],
              ],
            ),
    );
  }
}

class _DoctorCard extends StatelessWidget {
  const _DoctorCard({required this.doctor});

  final HospitalDoctor doctor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initial = doctor.name.trim().isEmpty
        ? '?'
        : String.fromCharCode(doctor.name.trim().runes.first).toUpperCase();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: AppDecorations.card(radius: AppSpacing.radiusLg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ClipOval(
            child: doctor.photoUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: doctor.photoUrl,
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                    errorWidget: (context, url, error) =>
                        _AvatarFallback(initial: initial),
                    placeholder: (context, url) =>
                        _AvatarFallback(initial: initial),
                  )
                : _AvatarFallback(initial: initial),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        doctor.name,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: AppColors.navy,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.verified_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                  ],
                ),
                if (doctor.specialty.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    doctor.specialty,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                if (doctor.bio.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    doctor.bio,
                    style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarFallback extends StatelessWidget {
  const _AvatarFallback({required this.initial});

  final String initial;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 50,
      height: 50,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        initial,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: AppColors.primaryDeep,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _ContactSection extends StatelessWidget {
  const _ContactSection({required this.hospital});

  final HospitalSummary hospital;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rows = <Widget>[
      if (hospital.phone.trim().isNotEmpty)
        _ContactRow(
          icon: Icons.call_outlined,
          label: l10n.hospitalCall,
          value: hospital.phone.trim(),
          onTap: () =>
              unawaited(_launchLink(context, hospital.phone, scheme: 'tel')),
        ),
      if (hospital.contactEmail.trim().isNotEmpty)
        _ContactRow(
          icon: Icons.mail_outline_rounded,
          label: l10n.email,
          value: hospital.contactEmail.trim(),
          onTap: () => unawaited(
            _launchLink(context, hospital.contactEmail, scheme: 'mailto'),
          ),
        ),
      if (hospital.websiteUrl.trim().isNotEmpty)
        _ContactRow(
          icon: Icons.language_rounded,
          label: l10n.hospitalWebsite,
          value: hospital.websiteUrl.trim(),
          onTap: () => unawaited(_launchLink(context, hospital.websiteUrl)),
        ),
      if (hospital.workingHours.trim().isNotEmpty)
        _ContactRow(
          icon: Icons.schedule_rounded,
          label: l10n.hospitalWorkingHours,
          value: hospital.workingHours.trim(),
        ),
    ];

    if (rows.isEmpty) {
      return _DetailSection(
        title: l10n.hospitalContact,
        child: _EmptySection(
          icon: Icons.contact_phone_outlined,
          title: l10n.noData,
          message: l10n.hospitalLocationUnavailable,
        ),
      );
    }

    return _DetailSection(
      title: l10n.hospitalContact,
      child: _DetailCard(
        child: Column(
          children: <Widget>[
            for (var i = 0; i < rows.length; i++) ...<Widget>[
              if (i > 0) const Divider(height: AppSpacing.lg),
              rows[i],
            ],
          ],
        ),
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final content = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, size: 17, color: AppColors.primary),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.gray500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        if (onTap != null)
          const Icon(
            Icons.open_in_new_rounded,
            size: 15,
            color: AppColors.gray400,
          ),
      ],
    );

    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      child: content,
    );
  }
}

class _LocationSection extends StatelessWidget {
  const _LocationSection({required this.hospital});

  final HospitalSummary hospital;

  Future<void> _open(BuildContext context, Uri? uri) async {
    final ok = await launchHospitalLink(context, uri);
    if (!context.mounted || ok) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).directionsUnavailable),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final directions = hospitalDirectionsUri(hospital);
    final map = hospitalMapUri(hospital);
    final address = hospital.address.trim();
    final location = hospital.locationLabel;

    if (directions == null && map == null) return const SizedBox.shrink();

    return _DetailSection(
      title: l10n.hospitalLocation,
      child: _DetailCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (address.isNotEmpty || location.isNotEmpty) ...<Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Icon(
                    Icons.place_outlined,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      address.isNotEmpty && location.isNotEmpty
                          ? '$address · $location'
                          : address.isNotEmpty
                          ? address
                          : location,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            LayoutBuilder(
              builder: (context, constraints) {
                final directionsButton = OutlinedButton.icon(
                  onPressed: directions == null
                      ? null
                      : () => unawaited(_open(context, directions)),
                  icon: const Icon(Icons.near_me_rounded, size: 17),
                  label: Text(l10n.hospitalDirections),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 46),
                  ),
                );
                final mapButton = FilledButton.icon(
                  onPressed: map == null
                      ? null
                      : () => unawaited(_open(context, map)),
                  icon: const Icon(Icons.map_outlined, size: 17),
                  label: Text(l10n.hospitalViewOnMap),
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 46)),
                );
                if (constraints.maxWidth < 300) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      directionsButton,
                      const SizedBox(height: AppSpacing.sm),
                      mapButton,
                    ],
                  );
                }
                return Row(
                  children: <Widget>[
                    Expanded(child: directionsButton),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: mapButton),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewsSection extends StatelessWidget {
  const _ReviewsSection({
    required this.rating,
    required this.reviewCount,
    required this.reviews,
  });

  final double? rating;
  final int? reviewCount;
  final List<HospitalReview> reviews;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (rating == null && reviews.isEmpty) {
      return _DetailSection(
        title: l10n.hospitalReviews,
        child: _EmptySection(
          icon: Icons.star_border_rounded,
          title: l10n.hospitalNoReviews,
          message: l10n.hospitalNoReviewsBody,
        ),
      );
    }

    return _DetailSection(
      title: l10n.hospitalReviews,
      child: Column(
        children: <Widget>[
          if (rating != null)
            _RatingSummary(rating: rating!, reviewCount: reviewCount),
          if (reviews.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            for (var i = 0; i < reviews.length; i++) ...<Widget>[
              if (i > 0) const SizedBox(height: AppSpacing.sm),
              _ReviewCard(review: reviews[i]),
            ],
          ] else ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            _EmptySection(
              icon: Icons.rate_review_outlined,
              title: l10n.hospitalNoReviews,
              message: l10n.hospitalNoReviewsBody,
            ),
          ],
        ],
      ),
    );
  }
}

class _RatingSummary extends StatelessWidget {
  const _RatingSummary({required this.rating, required this.reviewCount});

  final double rating;
  final int? reviewCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final count = reviewCount ?? 0;

    return _DetailCard(
      child: Row(
        children: <Widget>[
          Text(
            rating.toStringAsFixed(1),
            style: theme.textTheme.displaySmall?.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _Stars(rating: rating),
                if (count > 0) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    l10n.hospitalReviewsCount(count),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stars extends StatelessWidget {
  const _Stars({required this.rating, this.size = 17});

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (var i = 1; i <= 5; i++)
          Icon(
            rating >= i
                ? Icons.star_rounded
                : rating >= i - 0.5
                ? Icons.star_half_rounded
                : Icons.star_border_rounded,
            size: size,
            color: AppColors.gold,
          ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final HospitalReview review;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final created = review.createdAt;
    final author = review.author.trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: AppDecorations.card(radius: AppSpacing.radiusLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  author.isEmpty ? '—' : author,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (review.rating != null)
                _Stars(rating: review.rating!, size: 14),
            ],
          ),
          if (created != null) ...<Widget>[
            const SizedBox(height: 2),
            Text(
              DateFormat.yMMMd(AppLocalizations.of(context).localeName)
                  .format(created.toLocal()),
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.gray500,
              ),
            ),
          ],
          if (review.body.trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Text(
              review.body.trim(),
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptySection extends StatelessWidget {
  const _EmptySection({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xl,
      ),
      decoration: AppDecorations.card(radius: AppSpacing.radiusLg),
      child: Column(
        children: <Widget>[
          Icon(icon, size: 40, color: AppColors.gray400),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _BottomActionBar extends StatelessWidget {
  const _BottomActionBar({
    required this.hasContact,
    required this.onContact,
    required this.onBook,
  });

  final bool hasContact;
  final VoidCallback onContact;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final showLabels = width >= 560;
        final showBookIcon = width >= 400;
        final horizontal = width < 360 ? AppSpacing.md : AppSpacing.lg;
        final contactButton = showLabels
            ? SecondaryButton(
                label: l10n.hospitalContact,
                icon: Icons.chat_bubble_outline_rounded,
                onPressed: hasContact ? onContact : null,
              )
            : _ContactIconButton(
                enabled: hasContact,
                tooltip: l10n.hospitalContact,
                onPressed: onContact,
              );
        final bookButton = PrimaryButton(
          label: l10n.hospitalBookingRequest,
          icon: showBookIcon ? Icons.event_available_rounded : null,
          onPressed: onBook,
        );

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: const Border(top: BorderSide(color: AppColors.border)),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: AppColors.navy.withValues(alpha: 0.08),
                blurRadius: 18,
                offset: const Offset(0, -6),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            minimum: EdgeInsets.fromLTRB(
              horizontal,
              AppSpacing.md,
              horizontal,
              AppSpacing.md,
            ),
            child: showLabels
                ? Row(
                    children: <Widget>[
                      Expanded(child: contactButton),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: bookButton),
                    ],
                  )
                : Row(
                    children: <Widget>[
                      contactButton,
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: bookButton),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _ContactIconButton extends StatelessWidget {
  const _ContactIconButton({
    required this.enabled,
    required this.tooltip,
    required this.onPressed,
  });

  final bool enabled;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: SizedBox(
          width: 54,
          height: 54,
          child: OutlinedButton(
            onPressed: enabled ? onPressed : null,
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            child: const Icon(Icons.chat_bubble_outline_rounded, size: 20),
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.color,
    required this.background,
    required this.border,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final Color color;
  final Color background;
  final Color border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 4),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.62,
            ),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: color, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

String _formatPrice(double value, String locale) =>
    NumberFormat.currency(locale: locale, name: 'EGP').format(value);

Uri? _buildLinkUri(String rawUrl, String? scheme) {
  final value = rawUrl.trim();
  if (value.isEmpty) return null;
  switch (scheme) {
    case 'tel':
      return Uri.parse('tel:${value.replaceAll(RegExp(r'\s+'), '')}');
    case 'mailto':
      return Uri.parse('mailto:$value');
    default:
      return Uri.tryParse(value.contains('://') ? value : 'https://$value');
  }
}

Future<void> _launchLink(
  BuildContext context,
  String rawUrl, {
  String? scheme,
}) async {
  await _launchUri(context, _buildLinkUri(rawUrl, scheme));
}

Future<void> _launchUri(BuildContext context, Uri? uri) async {
  var launched = false;
  if (uri != null) {
    try {
      launched =
          await canLaunchUrl(uri) &&
          await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      launched = false;
    }
  }

  if (!context.mounted) return;
  if (!launched) {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
  }
}
