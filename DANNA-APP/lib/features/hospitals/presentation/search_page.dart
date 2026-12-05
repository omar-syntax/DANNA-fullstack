import 'dart:async';
import 'dart:ui';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/models/hospital.dart';
import '../../../core/models/paginated.dart';
import '../../../core/network/api_error_text.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/geo.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_fields.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/glass_container.dart';
import '../../../core/widgets/hospital_search_bar.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/open_street_map.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../nearby/data/location_service.dart';
import '../../nearby/presentation/location_providers.dart';
import 'hospitals_providers.dart';
import 'widgets/hospital_card.dart';
import 'widgets/hospital_map_pin.dart';

enum _ExploreMode { map, list }

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  static const String _sortName = 'name';
  static const String _sortAvailability = 'availability';
  static const String _sortDistance = 'distance';
  static const Duration _debounceDuration = Duration(milliseconds: 300);

  late final TextEditingController _searchController;
  final ScrollController _scrollController = ScrollController();
  Timer? _debounce;
  bool _loadingMore = false;
  bool _openedFromQuery = false;
  _ExploreMode _mode = _ExploreMode.map;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(hospitalFiltersProvider).search,
    );
    _searchController.addListener(_onTextChanged);
    _scrollController.addListener(_onScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_openedFromQuery) return;
    final filtersQuery = GoRouterState.of(context)
        .uri
        .queryParameters['filters'];
    if (filtersQuery == '1') {
      _openedFromQuery = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(_showFilterSheet(AppLocalizations.of(context)));
        }
      });
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.removeListener(_onTextChanged);
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(_debounceDuration, () {
      ref.read(hospitalFiltersProvider.notifier).setSearch(value);
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    ref.read(hospitalFiltersProvider.notifier).setSearch('');
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.extentAfter > 240) return;
    final page = ref.read(hospitalSearchProvider).value;
    final filters = ref.read(hospitalFiltersProvider);
    if (filters.sort == _sortDistance) return;
    if (page != null && page.hasMore) unawaited(_loadMore());
  }

  Future<void> _loadMore() async {
    if (!mounted || _loadingMore) return;
    setState(() => _loadingMore = true);
    try {
      await ref.read(hospitalSearchProvider.notifier).loadMore();
    } on Object {
      return;
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  Future<void> _refresh() =>
      ref.read(hospitalSearchProvider.notifier).refresh();

  Future<void> _selectNearest() async {
    final location = ref.read(currentLocationProvider);
    if (!location.hasLocation) {
      final ok = await ref.read(currentLocationProvider.notifier).locate();
      if (!mounted) return;
      if (!ok) {
        _showLocationError(ref.read(currentLocationProvider).failure);
        return;
      }
    }
    ref.read(hospitalFiltersProvider.notifier).setSort(_sortDistance);
  }

  void _showLocationError(LocationFailureKind? kind) {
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
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showFilterSheet(AppLocalizations l10n) async {
    final current = ref.read(hospitalFiltersProvider);
    final notifier = ref.read(hospitalFiltersProvider.notifier);
    final cityController = TextEditingController(text: current.city);
    final governorateController = TextEditingController(
      text: current.governorate,
    );
    var availableOnly = current.availableOnly;
    var sort = current.sort;

    try {
      await showAppBottomSheet<void>(
        context,
        title: l10n.searchFilters,
        child: StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                AppTextField(
                  label: l10n.searchCity,
                  hint: l10n.searchSelectCity,
                  controller: cityController,
                  prefixIcon: Icons.location_city_outlined,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: l10n.searchGovernorate,
                  hint: l10n.searchSelectGovernorate,
                  controller: governorateController,
                  prefixIcon: Icons.map_outlined,
                ),
                const SizedBox(height: AppSpacing.sm),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: availableOnly,
                  onChanged: (value) =>
                      setSheetState(() => availableOnly = value),
                  title: Text(l10n.searchAvailableOnly),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.searchSort,
                  style: Theme.of(sheetContext).textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: <Widget>[
                    ChoiceChip(
                      label: Text(l10n.searchSortName),
                      selected: sort == _sortName,
                      onSelected: (_) => setSheetState(() => sort = _sortName),
                    ),
                    ChoiceChip(
                      label: Text(l10n.searchSortAvailability),
                      selected: sort == _sortAvailability,
                      onSelected: (_) =>
                          setSheetState(() => sort = _sortAvailability),
                    ),
                    ChoiceChip(
                      label: Text(l10n.exploreNearest),
                      selected: sort == _sortDistance,
                      onSelected: (_) =>
                          setSheetState(() => sort = _sortDistance),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: SecondaryButton(
                        label: l10n.searchClearFilters,
                        onPressed: () {
                          _debounce?.cancel();
                          _searchController.clear();
                          notifier.reset();
                          Navigator.of(sheetContext).pop();
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: PrimaryButton(
                        label: l10n.filter,
                        onPressed: () {
                          notifier.setCity(cityController.text);
                          notifier.setGovernorate(governorateController.text);
                          notifier.setAvailableOnly(availableOnly);
                          notifier.setSort(sort);
                          Navigator.of(sheetContext).pop();
                          if (sort == _sortDistance) {
                            unawaited(_selectNearest());
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      );
    } finally {
      cityController.dispose();
      governorateController.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final filters = ref.watch(hospitalFiltersProvider);
    final resultsAsync = ref.watch(hospitalSearchProvider);
    final connectivity = ref.watch(isOnlineProvider);
    final location = ref.watch(currentLocationProvider);
    final page = resultsAsync.value;

    final items = page == null
        ? const <HospitalSummary>[]
        : _sorted(page, filters);
    final distances = _distances(items);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.contentMaxWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    AppSpacing.md,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              l10n.exploreTitle,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: AppColors.navy,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.exploreSubtitle,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.exploreOpenMap,
                        onPressed: () => context.push('/nearby'),
                        style: IconButton.styleFrom(
                          fixedSize: const Size(44, 44),
                          backgroundColor: AppColors.primarySoft,
                          foregroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusMd,
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.travel_explore_rounded),
                      ),
                    ],
                  ),
                ),
                if (connectivity.value == false)
                  OfflineBanner(message: l10n.offlineMessage),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: HospitalSearchBar(
                    controller: _searchController,
                    hint: l10n.homeSearchHint,
                    onChanged: _onSearchChanged,
                    onClear: _clearSearch,
                    onFilterTap: () => unawaited(_showFilterSheet(l10n)),
                    filterTooltip: l10n.searchFilters,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    children: <Widget>[
                      _FilterChip(
                        label: l10n.homeAvailableOnly,
                        icon: Icons.bed_outlined,
                        selected: filters.availableOnly,
                        onTap: () => ref
                            .read(hospitalFiltersProvider.notifier)
                            .setAvailableOnly(!filters.availableOnly),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _FilterChip(
                        label: l10n.exploreNearest,
                        icon: Icons.near_me_outlined,
                        selected: filters.sort == _sortDistance,
                        loading: location.isLoading,
                        onTap: filters.sort == _sortDistance
                            ? () => ref
                                  .read(hospitalFiltersProvider.notifier)
                                  .setSort(_sortName)
                            : () => unawaited(_selectNearest()),
                      ),
                      if (filters.city.isNotEmpty) ...<Widget>[
                        const SizedBox(width: AppSpacing.sm),
                        _FilterChip(
                          label: filters.city,
                          icon: Icons.location_city_outlined,
                          selected: true,
                          onTap: () => ref
                              .read(hospitalFiltersProvider.notifier)
                              .setCity(''),
                        ),
                      ],
                      if (filters.governorate.isNotEmpty) ...<Widget>[
                        const SizedBox(width: AppSpacing.sm),
                        _FilterChip(
                          label: filters.governorate,
                          icon: Icons.map_outlined,
                          selected: true,
                          onTap: () => ref
                              .read(hospitalFiltersProvider.notifier)
                              .setGovernorate(''),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: _ExploreModeToggle(
                    mapSelected: _mode == _ExploreMode.map,
                    mapLabel: l10n.exploreMapMode,
                    listLabel: l10n.exploreListMode,
                    onChanged: (map) => setState(
                      () => _mode = map ? _ExploreMode.map : _ExploreMode.list,
                    ),
                  ),
                ),
                if (filters.sort == _sortDistance && !location.hasLocation)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.md,
                      AppSpacing.lg,
                      0,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: AppColors.goldSoft,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusMd,
                        ),
                      ),
                      child: Row(
                        children: <Widget>[
                          const Icon(
                            Icons.info_outline_rounded,
                            size: 17,
                            color: AppColors.warning,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              l10n.exploreDistanceNeedsLocation,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.warning,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (page != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.md,
                      AppSpacing.lg,
                      AppSpacing.xs,
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            l10n.searchResultCount(page.total),
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                        if (resultsAsync.isLoading)
                          const SizedBox(
                            width: 15,
                            height: 15,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                      ],
                    ),
                  ),
                Expanded(
                  child: _body(
                    l10n: l10n,
                    resultsAsync: resultsAsync,
                    items: items,
                    distances: distances,
                    location: location.location,
                    locationLoading: location.isLoading,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _body({
    required AppLocalizations l10n,
    required AsyncValue<Paginated<HospitalSummary>> resultsAsync,
    required List<HospitalSummary> items,
    required Map<int, double> distances,
    required UserLocation? location,
    required bool locationLoading,
  }) {
    final showMap = _mode == _ExploreMode.map;
    final page = resultsAsync.value;
    final filters = ref.read(hospitalFiltersProvider);

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _refresh,
      child: CustomScrollView(
        controller: _scrollController,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: <Widget>[
          if (showMap)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                child: _ExploreMapPreview(
                  hospitals: items,
                  location: location,
                  locationLoading: locationLoading,
                  countLabel: l10n.nearbyResultsCount(items.length),
                  openMapLabel: l10n.exploreOpenMap,
                  hintLabel: l10n.exploreMapHint,
                  locateLabel: l10n.homeFindNearMe,
                  onOpenFullMap: () => context.push('/nearby'),
                  onLocate: () => unawaited(_selectNearest()),
                  onHospitalTap: (hospital) =>
                      context.push('/hospital/${hospital.id}'),
                ),
              ),
            ),
          ..._contentSlivers(
            l10n: l10n,
            page: page,
            resultsAsync: resultsAsync,
            items: items,
            distances: distances,
            filters: filters,
          ),
        ],
      ),
    );
  }

  List<Widget> _contentSlivers({
    required AppLocalizations l10n,
    required Paginated<HospitalSummary>? page,
    required AsyncValue<Paginated<HospitalSummary>> resultsAsync,
    required List<HospitalSummary> items,
    required Map<int, double> distances,
    required HospitalFilters filters,
  }) {
    if (resultsAsync.isLoading && page == null) {
      return <Widget>[
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: const HospitalListSkeleton(itemCount: 4),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(height: AppSpacing.floatingNavSpace(context)),
        ),
      ];
    }

    if (resultsAsync.hasError && page == null) {
      return <Widget>[
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: ErrorView(
              message: localizedApiError(resultsAsync.error, l10n),
              onRetry: () => unawaited(_refresh()),
              retryLabel: l10n.retry,
            ),
          ),
        ),
      ];
    }

    if (items.isEmpty) {
      return <Widget>[
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: EmptyView(
              icon: Icons.search_off_rounded,
              title: l10n.searchNoResults,
              message: l10n.searchNoResultsBody,
              action: SecondaryButton(
                label: l10n.searchClearFilters,
                icon: Icons.filter_alt_off_outlined,
                onPressed: () {
                  _debounce?.cancel();
                  _searchController.clear();
                  ref.read(hospitalFiltersProvider.notifier).reset();
                },
              ),
            ),
          ),
        ),
      ];
    }

    return <Widget>[
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            final hospital = items[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: HospitalCard(
                hospital: hospital,
                distanceKm: distances[hospital.id],
                onTap: () => context.push('/hospital/${hospital.id}'),
              ),
            );
          }, childCount: items.length),
        ),
      ),
      SliverToBoxAdapter(
        child: filters.sort == _sortDistance
            ? const SizedBox(height: AppSpacing.sm)
            : _ResultFooter(
                l10n: l10n,
                hasMore: page?.hasMore ?? false,
                loadingMore: _loadingMore,
                onLoadMore: () => unawaited(_loadMore()),
              ),
      ),
      SliverToBoxAdapter(
        child: SizedBox(height: AppSpacing.floatingNavSpace(context)),
      ),
    ];
  }

  List<HospitalSummary> _sorted(
    Paginated<HospitalSummary> page,
    HospitalFilters filters,
  ) {
    final items = <HospitalSummary>[...page.items];
    if (filters.sort == _sortDistance) {
      final location = ref.read(currentLocationProvider).location;
      if (location != null) {
        items.sort((a, b) {
          if (!a.hasCoordinates && !b.hasCoordinates) return 0;
          if (!a.hasCoordinates) return 1;
          if (!b.hasCoordinates) return -1;
          final da = Geo.distanceKm(
            location.latitude,
            location.longitude,
            a.latitude!,
            a.longitude!,
          );
          final db = Geo.distanceKm(
            location.latitude,
            location.longitude,
            b.latitude!,
            b.longitude!,
          );
          return da.compareTo(db);
        });
      }
    }
    return items;
  }

  Map<int, double> _distances(List<HospitalSummary> items) {
    final location = ref.read(currentLocationProvider).location;
    if (location == null) return const <int, double>{};
    final result = <int, double>{};
    for (final hospital in items) {
      if (!hospital.hasCoordinates) continue;
      result[hospital.id] = Geo.distanceKm(
        location.latitude,
        location.longitude,
        hospital.latitude!,
        hospital.longitude!,
      );
    }
    return result;
  }
}

/// Segmented Map/List switch that mirrors the reference prototype.
class _ExploreModeToggle extends StatelessWidget {
  const _ExploreModeToggle({
    required this.mapSelected,
    required this.mapLabel,
    required this.listLabel,
    required this.onChanged,
  });

  final bool mapSelected;
  final String mapLabel;
  final String listLabel;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.gray100,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _SegmentButton(
              label: mapLabel,
              icon: Icons.map_outlined,
              selected: mapSelected,
              onTap: () => onChanged(true),
            ),
          ),
          Expanded(
            child: _SegmentButton(
              label: listLabel,
              icon: Icons.view_list_rounded,
              selected: !mapSelected,
              onTap: () => onChanged(false),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: selected ? AppDecorations.softShadow : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              icon,
              size: 16,
              color: selected ? AppColors.primary : AppColors.onSurfaceMuted,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: selected ? AppColors.navy : AppColors.onSurfaceMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Real OpenStreetMap preview used inside Explore's Map segment. Tapping a
/// pin opens the hospital details, matching the reference behaviour.
class _ExploreMapPreview extends StatefulWidget {
  const _ExploreMapPreview({
    required this.hospitals,
    required this.location,
    required this.locationLoading,
    required this.countLabel,
    required this.openMapLabel,
    required this.hintLabel,
    required this.locateLabel,
    required this.onOpenFullMap,
    required this.onLocate,
    required this.onHospitalTap,
  });

  final List<HospitalSummary> hospitals;
  final UserLocation? location;
  final bool locationLoading;
  final String countLabel;
  final String openMapLabel;
  final String hintLabel;
  final String locateLabel;
  final VoidCallback onOpenFullMap;
  final VoidCallback onLocate;
  final ValueChanged<HospitalSummary> onHospitalTap;

  @override
  State<_ExploreMapPreview> createState() => _ExploreMapPreviewState();
}

class _ExploreMapPreviewState extends State<_ExploreMapPreview> {
  final MapController _controller = MapController();
  bool _ready = false;

  @override
  void didUpdateWidget(covariant _ExploreMapPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    final location = widget.location;
    if (!_ready || location == null) return;
    final previous = oldWidget.location;
    if (previous == null ||
        previous.latitude != location.latitude ||
        previous.longitude != location.longitude) {
      _controller.move(LatLng(location.latitude, location.longitude), 13.5);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final location = widget.location;
    LatLng? firstHospital;
    for (final hospital in widget.hospitals) {
      if (hospital.hasCoordinates) {
        firstHospital = LatLng(hospital.latitude!, hospital.longitude!);
        break;
      }
    }
    final target = location != null
        ? LatLng(location.latitude, location.longitude)
        : firstHospital ?? const LatLng(26.8206, 30.8025);
    final zoom = location != null
        ? 12.5
        : firstHospital != null
        ? 10.5
        : 5.5;

    final markers = <Marker>[
      for (final hospital in widget.hospitals)
        if (hospital.hasCoordinates)
          Marker(
            point: LatLng(hospital.latitude!, hospital.longitude!),
            width: 46,
            height: 58,
            alignment: Alignment.topCenter,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => widget.onHospitalTap(hospital),
              child: HospitalMapPin(hospital: hospital),
            ),
          ),
      if (location != null)
        Marker(
          point: LatLng(location.latitude, location.longitude),
          width: 40,
          height: 40,
          child: const UserMapDot(),
        ),
    ];

    return Container(
      height: 240,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: AppDecorations.softShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          FlutterMap(
            mapController: _controller,
            options: MapOptions(
              initialCenter: target,
              initialZoom: zoom,
              minZoom: 3,
              maxZoom: 19,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
              onMapReady: () {
                if (mounted) setState(() => _ready = true);
              },
            ),
            children: <Widget>[
              const OpenStreetMapTileLayer(),
              MarkerLayer(markers: markers),
            ],
          ),
          PositionedDirectional(
            top: 12,
            start: 12,
            child: _MapCountPill(label: widget.countLabel),
          ),
          PositionedDirectional(
            top: 10,
            end: 10,
            child: GlassIconButton(
              icon: Icons.open_in_full_rounded,
              tooltip: widget.openMapLabel,
              onPressed: widget.onOpenFullMap,
              size: 40,
            ),
          ),
          if (location == null)
            PositionedDirectional(
              start: 12,
              end: 12,
              bottom: 34,
              child: _MapLocationCta(
                label: widget.locateLabel,
                loading: widget.locationLoading,
                onPressed: widget.onLocate,
              ),
            )
          else
            PositionedDirectional(
              start: 12,
              bottom: 10,
              child: _MapHintPill(label: widget.hintLabel),
            ),
          const PositionedDirectional(
            bottom: 6,
            end: 8,
            child: OpenStreetMapAttribution(),
          ),
        ],
      ),
    );
  }
}

class _MapCountPill extends StatelessWidget {
  const _MapCountPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xE6FFFFFF),
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            border: Border.all(color: Colors.white),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.local_hospital_rounded,
                size: 14,
                color: AppColors.primary,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MapHintPill extends StatelessWidget {
  const _MapHintPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 220),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xD9FFFFFF),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: AppColors.onSurfaceMuted, fontSize: 10),
      ),
    );
  }
}

class _MapLocationCta extends StatelessWidget {
  const _MapLocationCta({
    required this.label,
    required this.loading,
    required this.onPressed,
  });

  final String label;
  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xE6FFFFFF),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: loading ? null : onPressed,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: <Widget>[
              if (loading)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                const Icon(
                  Icons.my_location_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.loading = false,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: loading ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: selected ? AppColors.primarySoft : Colors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          border: Border.all(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.4)
                : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (loading)
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Icon(
                icon,
                size: 16,
                color: selected ? AppColors.primary : AppColors.onSurfaceMuted,
              ),
            const SizedBox(width: 6),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: selected
                    ? AppColors.primaryDeep
                    : AppColors.onSurfaceMuted,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultFooter extends StatelessWidget {
  const _ResultFooter({
    required this.l10n,
    required this.hasMore,
    required this.loadingMore,
    required this.onLoadMore,
  });

  final AppLocalizations l10n;
  final bool hasMore;
  final bool loadingMore;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    if (loadingMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(l10n.searchLoadingMore),
          ],
        ),
      );
    }

    if (hasMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: Center(
          child: SecondaryButton(
            label: l10n.searchLoadMore,
            onPressed: onLoadMore,
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Text(
        l10n.searchAllLoaded,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }
}
