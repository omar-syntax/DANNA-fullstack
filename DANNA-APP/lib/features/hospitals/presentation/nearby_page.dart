import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/models/hospital.dart';
import '../../../core/models/paginated.dart';
import '../../../core/network/api_error_text.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/geo.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_fields.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/glass_container.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/open_street_map.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../nearby/data/location_service.dart';
import '../../nearby/presentation/location_providers.dart';
import 'hospital_map_actions.dart';
import 'hospitals_providers.dart';
import 'widgets/hospital_card.dart';
import 'widgets/hospital_map_pin.dart';

class NearbyPage extends ConsumerStatefulWidget {
  const NearbyPage({super.key, this.selectMode = false});

  /// When true the screen acts as a location picker: a pin stays in the map
  /// centre and confirming returns the chosen coordinates to the caller.
  final bool selectMode;

  @override
  ConsumerState<NearbyPage> createState() => _NearbyPageState();
}

class _NearbyPageState extends ConsumerState<NearbyPage> {
  final MapController _mapController = MapController();
  bool _mapReady = false;
  bool _autoLocated = false;
  bool _confirmingSelection = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _autoLocated) return;
      _autoLocated = true;
      final state = ref.read(currentLocationProvider);
      if (state.status == LocationStatus.idle) {
        unawaited(_locate());
      }
    });
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _locate() async {
    final ok = await ref.read(currentLocationProvider.notifier).locate();
    if (!mounted) return;
    if (!ok) {
      final failure = ref.read(currentLocationProvider).failure;
      _showLocationError(failure);
      return;
    }
    await _moveToLocation();
  }

  Future<void> _moveToLocation() async {
    final location = ref.read(currentLocationProvider).location;
    if (location == null || !_mapReady) return;
    _mapController.move(LatLng(location.latitude, location.longitude), 13.5);
  }

  void _changeZoom(double delta) {
    if (!_mapReady) return;
    final camera = _mapController.camera;
    final zoom = (camera.zoom + delta).clamp(3.0, 19.0).toDouble();
    _mapController.move(camera.center, zoom);
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(widget.selectMode ? '/hospitals' : '/explore');
    }
  }

  /// Confirms the map camera centre as the selected location, reverse-geocodes
  /// its label through the existing service, then returns to the caller. The
  /// hospitals list reacts to the shared location provider immediately.
  Future<void> _confirmSelection() async {
    if (_confirmingSelection) return;
    final fallback = ref.read(currentLocationProvider).location;
    if (!_mapReady && fallback == null) return;
    final center = _mapReady
        ? _mapController.camera.center
        : LatLng(fallback!.latitude, fallback.longitude);

    setState(() => _confirmingSelection = true);
    final ok = await ref
        .read(currentLocationProvider.notifier)
        .useCoordinates(
          latitude: center.latitude,
          longitude: center.longitude,
          languageCode: AppLocalizations.of(context).localeName,
        );
    if (!mounted) return;
    setState(() => _confirmingSelection = false);
    if (!ok) {
      _showLocationError(ref.read(currentLocationProvider).failure);
      return;
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/hospitals');
    }
  }

  double? _distanceFor(HospitalSummary hospital) {
    final location = ref.read(currentLocationProvider).location;
    if (location == null || !hospital.hasCoordinates) return null;
    return Geo.distanceKm(
      location.latitude,
      location.longitude,
      hospital.latitude!,
      hospital.longitude!,
    );
  }

  void _showLocationError(LocationFailureKind? kind) {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final message = switch (kind) {
      LocationFailureKind.servicesDisabled => l10n.locationServicesDisabled,
      LocationFailureKind.permissionDenied => l10n.locationPermissionDenied,
      LocationFailureKind.permissionPermanentlyDenied =>
        l10n.locationPermissionPermanentlyDenied,
      LocationFailureKind.timeout => l10n.locationTimeout,
      _ => l10n.locationUnavailable,
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: SnackBarAction(
            label: l10n.openSettings,
            onPressed: () =>
                ref.read(currentLocationProvider.notifier).openSettings(),
          ),
        ),
      );
  }

  Future<void> _openChangeLocation() async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    var busy = false;
    try {
      await showAppBottomSheet<void>(
        context,
        title: l10n.changeLocation,
        child: StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            Future<void> apply() async {
              if (busy) return;
              setSheetState(() => busy = true);
              final ok = await ref
                  .read(currentLocationProvider.notifier)
                  .useAddress(controller.text, languageCode: l10n.localeName);
              if (!sheetContext.mounted) return;
              setSheetState(() => busy = false);
              if (ok) {
                Navigator.of(sheetContext).pop();
                await _moveToLocation();
              } else {
                _showLocationError(ref.read(currentLocationProvider).failure);
              }
            }

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  l10n.changeLocationBody,
                  style: Theme.of(sheetContext).textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: l10n.locationSearchLabel,
                  hint: l10n.locationSearchHint,
                  controller: controller,
                  prefixIcon: Icons.search_rounded,
                  onChanged: (_) {},
                ),
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                  label: l10n.locationSearchAction,
                  loading: busy,
                  icon: Icons.search_rounded,
                  onPressed: () => unawaited(apply()),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextButton.icon(
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    unawaited(_locate());
                  },
                  icon: const Icon(Icons.my_location_rounded, size: 18),
                  label: Text(l10n.useCurrentLocation),
                ),
              ],
            );
          },
        ),
      );
    } finally {
      controller.dispose();
    }
  }

  Future<void> _openDirections(HospitalSummary hospital) async {
    final uri = hospitalDirectionsUri(hospital);
    final ok = await launchHospitalLink(context, uri);
    if (!mounted || ok) return;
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
    final locationState = ref.watch(currentLocationProvider);
    final hospitalsAsync = ref.watch(allHospitalsProvider);
    final allHospitals =
        hospitalsAsync.value?.items ?? const <HospitalSummary>[];

    final sorted = <HospitalSummary>[...allHospitals];
    final location = locationState.location;
    sorted.sort((a, b) {
      if (location == null) {
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      }
      final da = a.hasCoordinates ? _distanceFor(a) : null;
      final db = b.hasCoordinates ? _distanceFor(b) : null;
      if (da == null && db == null) {
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      }
      if (da == null) return 1;
      if (db == null) return -1;
      return da.compareTo(db);
    });

    final needsPermission = _needsLocationPermission(locationState);

    ref.listen<LocationState>(currentLocationProvider, (previous, next) {
      if (next.hasLocation && previous?.hasLocation != true) {
        unawaited(_moveToLocation());
      }
    });

    return Scaffold(
      body: Stack(
        children: <Widget>[
          Positioned.fill(
            child: _NearbyMap(
              controller: _mapController,
              location: location,
              hospitals: allHospitals,
              onMapReady: () {
                if (!mounted) return;
                setState(() => _mapReady = true);
                final currentLocation = ref
                    .read(currentLocationProvider)
                    .location;
                if (currentLocation != null) {
                  _mapController.move(
                    LatLng(currentLocation.latitude, currentLocation.longitude),
                    13.5,
                  );
                }
              },
              onMarkerTap: (hospital) =>
                  context.push('/hospital/${hospital.id}'),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  0,
                ),
                child: _MapTopBar(
                  locationState: locationState,
                  onBack: _goBack,
                  onRefresh: () => unawaited(_locate()),
                  onChange: () => unawaited(_openChangeLocation()),
                  onOpenSettings: () => unawaited(
                    ref.read(currentLocationProvider.notifier).openSettings(),
                  ),
                ),
              ),
            ),
          ),
          if (needsPermission && !widget.selectMode)
            Positioned(
              top: 150,
              left: AppSpacing.lg,
              right: AppSpacing.lg,
              child: _PermissionPanel(
                errorText: _locationErrorText(l10n, locationState.failure),
                busy: locationState.isLoading,
                onRetry: () => unawaited(_locate()),
                onOpenSettings: () => unawaited(
                  ref.read(currentLocationProvider.notifier).openSettings(),
                ),
              ),
            ),
          if (!needsPermission || widget.selectMode)
            Positioned(
              right: AppSpacing.lg,
              top: widget.selectMode ? 150 : null,
              bottom: widget.selectMode
                  ? null
                  : MediaQuery.sizeOf(context).height * 0.38,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  _MapZoomControls(
                    onZoomIn: () => _changeZoom(1),
                    onZoomOut: () => _changeZoom(-1),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _LocateOnMapButton(
                    loading: locationState.isLoading,
                    label: l10n.useCurrentLocation,
                    onPressed: () => unawaited(_locate()),
                  ),
                ],
              ),
            ),
          if (widget.selectMode) const _MapCenterPin(),
          if (widget.selectMode)
            Positioned(
              left: AppSpacing.lg,
              right: AppSpacing.lg,
              bottom: 0,
              child: SafeArea(
                top: false,
                minimum: const EdgeInsets.only(bottom: AppSpacing.lg),
                child: _MapSelectionPanel(
                  title: l10n.pickLocationTitle,
                  body: l10n.pickLocationBody,
                  confirmLabel: l10n.useThisLocation,
                  busy: _confirmingSelection,
                  onConfirm: () => unawaited(_confirmSelection()),
                ),
              ),
            ),
          if (!widget.selectMode)
            DraggableScrollableSheet(
              initialChildSize: 0.36,
              minChildSize: 0.26,
              maxChildSize: 0.8,
              snap: true,
              snapSizes: const <double>[0.36, 0.8],
              builder: (context, scrollController) {
                return _NearbyPanel(
                  scrollController: scrollController,
                  hospitals: sorted,
                  hospitalsAsync: hospitalsAsync,
                  locationState: locationState,
                  distanceFor: _distanceFor,
                  onRetry: () =>
                      ref.read(allHospitalsProvider.notifier).refresh(),
                  onRefreshLocation: () => unawaited(_locate()),
                  onOpenDetails: (hospital) =>
                      context.push('/hospital/${hospital.id}'),
                  onOpenDirections: (hospital) =>
                      unawaited(_openDirections(hospital)),
                  missingCoordinates:
                      allHospitals.isNotEmpty &&
                      allHospitals.every(
                        (hospital) => !hospital.hasCoordinates,
                      ),
                );
              },
            ),
        ],
      ),
    );
  }

  bool _needsLocationPermission(LocationState state) {
    if (state.status != LocationStatus.error) return false;
    return switch (state.failure) {
      LocationFailureKind.permissionDenied ||
      LocationFailureKind.permissionPermanentlyDenied ||
      LocationFailureKind.servicesDisabled => true,
      _ => false,
    };
  }
}

class _MapCenterPin extends StatelessWidget {
  const _MapCenterPin();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Transform.translate(
              offset: const Offset(0, -26),
              child: Icon(
                Icons.location_on_rounded,
                size: 52,
                color: AppColors.primary,
                shadows: const <Shadow>[
                  Shadow(
                    color: Color(0x55102F50),
                    blurRadius: 16,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
            ),
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: AppColors.navy.withValues(alpha: 0.18),
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapSelectionPanel extends StatelessWidget {
  const _MapSelectionPanel({
    required this.title,
    required this.body,
    required this.confirmLabel,
    required this.busy,
    required this.onConfirm,
  });

  final String title;
  final String body;
  final String confirmLabel;
  final bool busy;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.97),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: Colors.white),
        boxShadow: AppDecorations.floatingShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
                  Icons.my_location_rounded,
                  color: AppColors.primary,
                  size: 21,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.onSurfaceMuted,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            label: confirmLabel,
            icon: Icons.check_rounded,
            loading: busy,
            onPressed: busy ? null : onConfirm,
          ),
          const SizedBox(height: AppSpacing.sm),
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: OpenStreetMapAttribution(),
          ),
        ],
      ),
    );
  }
}

class _MapTopBar extends StatelessWidget {
  const _MapTopBar({
    required this.locationState,
    required this.onBack,
    required this.onRefresh,
    required this.onChange,
    required this.onOpenSettings,
  });

  final LocationState locationState;
  final VoidCallback onBack;
  final VoidCallback onRefresh;
  final VoidCallback onChange;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final location = locationState.location;
    final hasError = locationState.status == LocationStatus.error;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final label = location == null
        ? l10n.yourLocation
        : (location.isManual ? location.label : l10n.yourLocation);
    final detail = switch (locationState.status) {
      LocationStatus.loading => l10n.locating,
      LocationStatus.error => _locationErrorText(l10n, locationState.failure),
      _ =>
        location == null
            ? l10n.locationNotShared
            : (location.isManual
                  ? l10n.selectedLocation
                  : (location.label.isEmpty
                        ? l10n.yourLocation
                        : location.label)),
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        GlassIconButton(
          icon: isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
          tooltip: l10n.back,
          onPressed: onBack,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: GlassContainer(
            radius: AppSpacing.radiusLg,
            blur: 16,
            color: const Color(0xE6FFFFFF),
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: <Widget>[
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: hasError
                        ? AppColors.goldSoft
                        : AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    hasError
                        ? Icons.location_off_outlined
                        : Icons.my_location_rounded,
                    size: 20,
                    color: hasError ? AppColors.warning : AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: AppColors.navy,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        detail,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: hasError
                              ? AppColors.warning
                              : AppColors.onSurfaceMuted,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                if (hasError)
                  IconButton(
                    tooltip: l10n.openSettings,
                    onPressed: onOpenSettings,
                    icon: const Icon(Icons.settings_rounded, size: 20),
                    color: AppColors.warning,
                  )
                else
                  TextButton(
                    onPressed: onChange,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, 38),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                      ),
                      foregroundColor: AppColors.primary,
                    ),
                    child: Text(l10n.change),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        GlassIconButton(
          icon: Icons.refresh_rounded,
          tooltip: l10n.refreshLocation,
          onPressed: onRefresh,
        ),
      ],
    );
  }
}

class _PermissionPanel extends StatelessWidget {
  const _PermissionPanel({
    required this.errorText,
    required this.busy,
    required this.onRetry,
    required this.onOpenSettings,
  });

  final String errorText;
  final bool busy;
  final VoidCallback onRetry;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: AppDecorations.floatingShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.goldSoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.location_off_rounded,
              color: AppColors.warning,
              size: 26,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.nearbyLocationNeededTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.nearbyLocationNeededBody,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.onSurfaceMuted,
              height: 1.6,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            errorText,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              color: AppColors.warning,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: PrimaryButton(
              label: l10n.retry,
              icon: Icons.my_location_rounded,
              loading: busy,
              onPressed: busy ? null : onRetry,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton.icon(
            onPressed: onOpenSettings,
            icon: const Icon(Icons.settings_rounded, size: 18),
            label: Text(l10n.openSettings),
          ),
        ],
      ),
    );
  }
}

class _LocateOnMapButton extends StatelessWidget {
  const _LocateOnMapButton({
    required this.loading,
    required this.label,
    required this.onPressed,
  });

  final bool loading;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      radius: 28,
      blur: 14,
      color: const Color(0xF2FFFFFF),
      padding: EdgeInsets.zero,
      child: SizedBox(
        width: 52,
        height: 52,
        child: IconButton(
          tooltip: label,
          onPressed: loading ? null : onPressed,
          icon: loading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.2),
                )
              : const Icon(Icons.my_location_rounded),
          color: AppColors.primary,
          iconSize: 22,
        ),
      ),
    );
  }
}

class _MapZoomControls extends StatelessWidget {
  const _MapZoomControls({required this.onZoomIn, required this.onZoomOut});

  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GlassContainer(
      radius: 20,
      blur: 14,
      color: const Color(0xF2FFFFFF),
      padding: EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          IconButton(
            tooltip: l10n.mapZoomIn,
            onPressed: onZoomIn,
            icon: const Icon(Icons.add_rounded),
            color: AppColors.primary,
            constraints: const BoxConstraints.tightFor(width: 48, height: 48),
          ),
          const Divider(height: 1, indent: 8, endIndent: 8),
          IconButton(
            tooltip: l10n.mapZoomOut,
            onPressed: onZoomOut,
            icon: const Icon(Icons.remove_rounded),
            color: AppColors.primary,
            constraints: const BoxConstraints.tightFor(width: 48, height: 48),
          ),
        ],
      ),
    );
  }
}

class _NearbyMap extends StatelessWidget {
  const _NearbyMap({
    required this.controller,
    required this.location,
    required this.hospitals,
    required this.onMapReady,
    required this.onMarkerTap,
  });

  final MapController controller;
  final UserLocation? location;
  final List<HospitalSummary> hospitals;
  final VoidCallback onMapReady;
  final ValueChanged<HospitalSummary> onMarkerTap;

  @override
  Widget build(BuildContext context) {
    final current = location;
    final markers = <Marker>[
      for (final hospital in hospitals)
        if (hospital.hasCoordinates)
          Marker(
            point: LatLng(hospital.latitude!, hospital.longitude!),
            width: 46,
            height: 58,
            alignment: Alignment.topCenter,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onMarkerTap(hospital),
              child: HospitalMapPin(hospital: hospital),
            ),
          ),
      if (current != null)
        Marker(
          point: LatLng(current.latitude, current.longitude),
          width: 40,
          height: 40,
          child: const UserMapDot(),
        ),
    ];

    LatLng? firstHospital;
    for (final hospital in hospitals) {
      if (hospital.hasCoordinates) {
        firstHospital = LatLng(hospital.latitude!, hospital.longitude!);
        break;
      }
    }

    final target = current != null
        ? LatLng(current.latitude, current.longitude)
        : firstHospital ?? const LatLng(26.8206, 30.8025);
    final zoom = current != null
        ? 13.5
        : firstHospital != null
        ? 10.5
        : 5.5;

    return FlutterMap(
      mapController: controller,
      options: MapOptions(
        initialCenter: target,
        initialZoom: zoom,
        minZoom: 3,
        maxZoom: 19,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
        onMapReady: onMapReady,
      ),
      children: <Widget>[
        const OpenStreetMapTileLayer(),
        MarkerLayer(markers: markers),
      ],
    );
  }
}

class _NearbyPanel extends StatelessWidget {
  const _NearbyPanel({
    required this.scrollController,
    required this.hospitals,
    required this.hospitalsAsync,
    required this.locationState,
    required this.distanceFor,
    required this.onRetry,
    required this.onRefreshLocation,
    required this.onOpenDetails,
    required this.onOpenDirections,
    required this.missingCoordinates,
  });

  final ScrollController scrollController;
  final List<HospitalSummary> hospitals;
  final AsyncValue<Paginated<HospitalSummary>> hospitalsAsync;
  final LocationState locationState;
  final double? Function(HospitalSummary) distanceFor;
  final VoidCallback onRetry;
  final VoidCallback onRefreshLocation;
  final ValueChanged<HospitalSummary> onOpenDetails;
  final ValueChanged<HospitalSummary> onOpenDirections;
  final bool missingCoordinates;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Color(0x1F102F50),
            blurRadius: 30,
            offset: Offset(0, -8),
          ),
        ],
      ),
      child: CustomScrollView(
        controller: scrollController,
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: Column(
              children: <Widget>[
                Container(
                  width: 42,
                  height: 5,
                  margin: const EdgeInsets.only(top: AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.gray300,
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    AppSpacing.sm,
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              l10n.nearbyTitle,
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: AppColors.navy,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.nearbyResultsCount(hospitals.length),
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            const OpenStreetMapAttribution(),
                          ],
                        ),
                      ),
                      if (locationState.status == LocationStatus.loading)
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      else
                        TextButton.icon(
                          onPressed: onRefreshLocation,
                          icon: const Icon(Icons.near_me_outlined, size: 17),
                          label: Text(l10n.refresh),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(0, 40),
                            foregroundColor: AppColors.primary,
                          ),
                        ),
                    ],
                  ),
                ),
                if (locationState.status == LocationStatus.error)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      0,
                      AppSpacing.lg,
                      AppSpacing.sm,
                    ),
                    child: _LocationPrompt(
                      message: _locationErrorText(l10n, locationState.failure),
                      onRetry: onRefreshLocation,
                    ),
                  ),
                if (missingCoordinates)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      0,
                      AppSpacing.lg,
                      AppSpacing.sm,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.sm + 2),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusMd,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Icon(
                            Icons.info_outline_rounded,
                            size: 17,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              l10n.nearbyNoCoordinates,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.onSurfaceMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (hospitalsAsync.isLoading && hospitals.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: HospitalListSkeleton(itemCount: 2),
              ),
            )
          else if (hospitalsAsync.hasError && hospitals.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.lg,
                ),
                child: ErrorView(
                  message: localizedApiError(hospitalsAsync.error, l10n),
                  onRetry: onRetry,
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
                child: EmptyView(
                  icon: Icons.location_city_outlined,
                  title: l10n.nearbyEmpty,
                  message: l10n.nearbyEmptyBody,
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final hospital = hospitals[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: HospitalCard(
                      hospital: hospital,
                      compact: true,
                      distanceKm: distanceFor(hospital),
                      onTap: () => onOpenDetails(hospital),
                      trailing: IconButton(
                        tooltip: l10n.getDirections,
                        onPressed: () => onOpenDirections(hospital),
                        icon: const Icon(
                          Icons.near_me_rounded,
                          size: 18,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  );
                }, childCount: hospitals.length),
              ),
            ),
          SliverToBoxAdapter(
            child: SizedBox(height: AppSpacing.floatingNavSpace(context)),
          ),
        ],
      ),
    );
  }
}

class _LocationPrompt extends StatelessWidget {
  const _LocationPrompt({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.goldSoft,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(
            Icons.location_off_rounded,
            size: 18,
            color: AppColors.warning,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.warning),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 36),
              foregroundColor: AppColors.warning,
            ),
            child: Text(l10n.retry),
          ),
        ],
      ),
    );
  }
}

String _locationErrorText(AppLocalizations l10n, LocationFailureKind? kind) =>
    switch (kind) {
      LocationFailureKind.servicesDisabled => l10n.locationServicesDisabled,
      LocationFailureKind.permissionDenied => l10n.locationPermissionDenied,
      LocationFailureKind.permissionPermanentlyDenied =>
        l10n.locationPermissionPermanentlyDenied,
      LocationFailureKind.timeout => l10n.locationTimeout,
      _ => l10n.locationUnavailable,
    };
