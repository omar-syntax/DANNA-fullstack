// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/hospital.dart';
import '../../../core/network/api_error_text.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/geo.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../nearby/data/location_service.dart';
import '../../nearby/presentation/location_providers.dart';
import 'hospitals_providers.dart';
import 'widgets/hospital_card.dart';

/// Dedicated hospital discovery screen. It reuses the public mobile hospitals
/// endpoint (through [allHospitalsProvider]) and the shared location/map flow;
/// nothing on this page is mocked or invented locally.
class HospitalsPage extends ConsumerStatefulWidget {
  const HospitalsPage({super.key});

  @override
  ConsumerState<HospitalsPage> createState() => _HospitalsPageState();
}

class _HospitalsPageState extends ConsumerState<HospitalsPage> {
  final TextEditingController _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openLocationPicker() async {
    await context.push('/nearby?select=1');
  }

  Future<void> _locate() async {
    final ok = await ref.read(currentLocationProvider.notifier).locate();
    if (!mounted || ok) return;
    final l10n = AppLocalizations.of(context);
    final failure = ref.read(currentLocationProvider).failure;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(_locationMessage(l10n, failure)),
          action: SnackBarAction(
            label: l10n.openSettings,
            onPressed: () =>
                ref.read(currentLocationProvider.notifier).openSettings(),
          ),
        ),
      );
  }

  double? _distanceFor(HospitalSummary hospital, UserLocation? location) {
    if (location == null || !hospital.hasCoordinates) return null;
    return Geo.distanceKm(
      location.latitude,
      location.longitude,
      hospital.latitude!,
      hospital.longitude!,
    );
  }

  List<HospitalSummary> _visibleHospitals(
    List<HospitalSummary> hospitals,
    UserLocation? location,
  ) {
    final needle = _query.trim().toLowerCase();
    final filtered = needle.isEmpty
        ? <HospitalSummary>[...hospitals]
        : hospitals.where((hospital) {
            final haystack = <String>[
              hospital.name,
              hospital.address,
              hospital.city,
              hospital.governorate,
              hospital.shortDescription,
            ].join(' ').toLowerCase();
            return haystack.contains(needle);
          }).toList();

    filtered.sort((a, b) {
      if (location != null) {
        final distanceA = _distanceFor(a, location);
        final distanceB = _distanceFor(b, location);
        if (distanceA != null && distanceB != null) {
          return distanceA.compareTo(distanceB);
        }
        if (distanceA != null) return -1;
        if (distanceB != null) return 1;
      }
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locationState = ref.watch(currentLocationProvider);
    final hospitalsAsync = ref.watch(allHospitalsProvider);
    final location = locationState.location;
    final allHospitals =
        hospitalsAsync.value?.items ?? const <HospitalSummary>[];
    final hospitals = _visibleHospitals(allHospitals, location);
    final isSearching = _query.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () =>
                  ref.read(allHospitalsProvider.notifier).refresh(),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: <Widget>[
                  SliverToBoxAdapter(
                    child: AppPageHeader(
                      title: l10n.hospitalsTitle,
                      subtitle: l10n.hospitalsSubtitle,
                      fallbackLocation: '/',
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      0,
                      AppSpacing.lg,
                      AppSpacing.md,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: _LocationCard(
                        state: locationState,
                        onPick: _openLocationPicker,
                        onLocate: _locate,
                        onOpenSettings: () => ref
                            .read(currentLocationProvider.notifier)
                            .openSettings(),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      0,
                      AppSpacing.lg,
                      AppSpacing.md,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: _HospitalsSearchField(
                        controller: _search,
                        hint: l10n.hospitalsSearchHint,
                        onChanged: (value) => setState(() => _query = value),
                        onClear: () {
                          _search.clear();
                          setState(() => _query = '');
                        },
                      ),
                    ),
                  ),
                  if (hospitalsAsync.isLoading && allHospitals.isEmpty)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                        ),
                        child: HospitalListSkeleton(itemCount: 3),
                      ),
                    )
                  else if (hospitalsAsync.hasError && allHospitals.isEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.lg,
                        ),
                        child: ErrorView(
                          message: localizedApiError(
                            hospitalsAsync.error,
                            l10n,
                          ),
                          onRetry: () =>
                              ref.read(allHospitalsProvider.notifier).refresh(),
                          retryLabel: l10n.retry,
                        ),
                      ),
                    )
                  else if (hospitals.isEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.lg,
                        ),
                        child: isSearching
                            ? EmptyView(
                                icon: Icons.search_off_rounded,
                                title: l10n.hospitalsSearchNoResults,
                                message: l10n.hospitalsSearchNoResultsBody,
                                action: SecondaryButton(
                                  label: l10n.hospitalsClearSearch,
                                  icon: Icons.filter_alt_off_rounded,
                                  onPressed: () {
                                    _search.clear();
                                    setState(() => _query = '');
                                  },
                                ),
                              )
                            : EmptyView(
                                icon: Icons.local_hospital_outlined,
                                title: l10n.hospitalsEmpty,
                                message: l10n.hospitalsEmptyBody,
                                action: SecondaryButton(
                                  label: l10n.retry,
                                  icon: Icons.refresh_rounded,
                                  onPressed: () => ref
                                      .read(allHospitalsProvider.notifier)
                                      .refresh(),
                                ),
                              ),
                      ),
                    )
                  else ...<Widget>[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          0,
                          AppSpacing.lg,
                          AppSpacing.sm,
                        ),
                        child: _ResultsHeading(
                          title: isSearching
                              ? l10n.hospitalsResultsTitle
                              : l10n.hospitalsListTitle,
                          countLabel: l10n.homeHospitalsCount(hospitals.length),
                          sortedByDistance: location != null,
                          sortedLabel: l10n.hospitalsSortedByDistance,
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final hospital = hospitals[index];
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.md,
                            ),
                            child: HospitalCard(
                              hospital: hospital,
                              distanceKm: _distanceFor(hospital, location),
                              onTap: () =>
                                  context.push('/hospital/${hospital.id}'),
                            ),
                          );
                        }, childCount: hospitals.length),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.sm,
                          AppSpacing.lg,
                          0,
                        ),
                        child: Text(
                          l10n.hospitalReportedWarning,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: AppColors.gray400,
                                fontSize: 10.5,
                                height: 1.6,
                              ),
                        ),
                      ),
                    ),
                  ],
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height:
                          MediaQuery.paddingOf(context).bottom + AppSpacing.xl,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LocationCard extends StatelessWidget {
  const _LocationCard({
    required this.state,
    required this.onPick,
    required this.onLocate,
    required this.onOpenSettings,
  });

  final LocationState state;
  final VoidCallback onPick;
  final VoidCallback onLocate;
  final VoidCallback onOpenSettings;

  bool get _permissionBlocked => switch (state.failure) {
    LocationFailureKind.permissionDenied ||
    LocationFailureKind.permissionPermanentlyDenied ||
    LocationFailureKind.servicesDisabled => true,
    _ => false,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final hasLocation = state.hasLocation;
    final label = state.location?.label.trim() ?? '';

    final headline = state.isLoading
        ? l10n.locating
        : hasLocation
        ? (state.location!.isManual
              ? l10n.selectedLocation
              : l10n.currentLocation)
        : l10n.hospitalsSetLocation;
    final detail = state.isLoading
        ? l10n.hospitalsLocationBody
        : hasLocation
        ? (label.isEmpty ? l10n.currentLocation : label)
        : state.status == LocationStatus.error
        ? _locationMessage(l10n, state.failure)
        : l10n.hospitalsLocationBody;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPick,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        child: Ink(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: <Color>[
                Colors.white,
                Color(0xFFEFFAF8),
                Color(0xFFE8F7F8),
              ],
            ),
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            border: Border.all(color: Colors.white),
            boxShadow: AppDecorations.cardShadow,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        gradient: AppColors.tealGradient,
                        borderRadius: BorderRadius.circular(17),
                        boxShadow: AppDecorations.softShadow,
                      ),
                      child: const Icon(
                        Icons.location_on_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            headline,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: AppColors.navy,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            detail,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: state.status == LocationStatus.error
                                  ? AppColors.warning
                                  : AppColors.onSurfaceMuted,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (state.isLoading)
                      const Padding(
                        padding: EdgeInsetsDirectional.only(
                          start: AppSpacing.sm,
                        ),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                PrimaryButton(
                  label: hasLocation
                      ? l10n.changeLocation
                      : l10n.chooseLocationOnMap,
                  icon: Icons.map_outlined,
                  onPressed: state.isLoading ? null : onPick,
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  children: <Widget>[
                    TextButton.icon(
                      onPressed: state.isLoading ? null : onLocate,
                      icon: const Icon(Icons.my_location_rounded, size: 18),
                      label: Text(l10n.useCurrentLocation),
                    ),
                    if (_permissionBlocked)
                      TextButton.icon(
                        onPressed: onOpenSettings,
                        icon: const Icon(Icons.settings_rounded, size: 18),
                        label: Text(l10n.openSettings),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HospitalsSearchField extends StatelessWidget {
  const _HospitalsSearchField({
    required this.controller,
    required this.hint,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.border),
        boxShadow: AppDecorations.softShadow,
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: hint,
          hintMaxLines: 1,
          border: InputBorder.none,
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.primary,
          ),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: MaterialLocalizations.of(context)
                      .deleteButtonTooltip,
                  onPressed: onClear,
                  icon: const Icon(Icons.close_rounded, size: 20),
                ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 15,
          ),
        ),
      ),
    );
  }
}

class _ResultsHeading extends StatelessWidget {
  const _ResultsHeading({
    required this.title,
    required this.countLabel,
    required this.sortedByDistance,
    required this.sortedLabel,
  });

  final String title;
  final String countLabel;
  final bool sortedByDistance;
  final String sortedLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: AppColors.navy,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (sortedByDistance) ...<Widget>[
                const SizedBox(height: 2),
                Row(
                  children: <Widget>[
                    const Icon(
                      Icons.near_me_rounded,
                      size: 13,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        sortedLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.onSurfaceMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          ),
          child: Text(
            countLabel,
            style: theme.textTheme.labelSmall?.copyWith(
              color: AppColors.primaryDeep,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

String _locationMessage(AppLocalizations l10n, LocationFailureKind? kind) =>
    switch (kind) {
      LocationFailureKind.servicesDisabled => l10n.locationServicesDisabled,
      LocationFailureKind.permissionDenied => l10n.locationPermissionDenied,
      LocationFailureKind.permissionPermanentlyDenied =>
        l10n.locationPermissionPermanentlyDenied,
      LocationFailureKind.timeout => l10n.locationTimeout,
      _ => l10n.locationUnavailable,
    };
