import 'dart:async';

import 'package:danna_app/core/constants/api_constants.dart';
import 'package:danna_app/core/models/hospital.dart';
import 'package:danna_app/core/models/paginated.dart';
import 'package:danna_app/core/providers/core_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/hospital_cache.dart';
import '../data/hospitals_repository.dart';

final hospitalsRepositoryProvider = Provider<HospitalsRepository>(
  (ref) => HospitalsRepository(ref.watch(apiClientProvider)),
);

final hospitalCacheProvider = Provider<HospitalPageCache>(
  (ref) =>
      HospitalPageCache(ref.watch(appPreferencesProvider).sharedPreferences),
);

class HospitalFilters {
  const HospitalFilters({
    this.search = '',
    this.city = '',
    this.governorate = '',
    this.availableOnly = false,
    this.sort = 'name',
  });

  final String search;
  final String city;
  final String governorate;
  final bool availableOnly;
  final String sort;

  bool get isFiltered =>
      search.isNotEmpty ||
      city.isNotEmpty ||
      governorate.isNotEmpty ||
      availableOnly ||
      sort != 'name';

  /// Stable cache identity for one filtered first page.
  String get cacheKey =>
      'search:${search.toLowerCase().trim()}|'
      '${city.toLowerCase().trim()}|'
      '${governorate.toLowerCase().trim()}|'
      '$availableOnly|$sort';

  HospitalFilters copyWith({
    String? search,
    String? city,
    String? governorate,
    bool? availableOnly,
    String? sort,
  }) {
    return HospitalFilters(
      search: search ?? this.search,
      city: city ?? this.city,
      governorate: governorate ?? this.governorate,
      availableOnly: availableOnly ?? this.availableOnly,
      sort: sort ?? this.sort,
    );
  }
}

final hospitalFiltersProvider =
    NotifierProvider<HospitalFiltersNotifier, HospitalFilters>(
      HospitalFiltersNotifier.new,
    );

class HospitalFiltersNotifier extends Notifier<HospitalFilters> {
  @override
  HospitalFilters build() => const HospitalFilters();

  void setSearch(String value) => state = state.copyWith(search: value.trim());
  void setCity(String value) => state = state.copyWith(city: value.trim());
  void setGovernorate(String value) =>
      state = state.copyWith(governorate: value.trim());
  void setAvailableOnly(bool value) =>
      state = state.copyWith(availableOnly: value);
  void setSort(String value) => state = state.copyWith(sort: value);
  void reset() => state = const HospitalFilters();
}

/// Search results are kept visible from a local cache while a refresh runs in
/// the background. This avoids blank screens on cold starts and tab switches.
final hospitalSearchProvider =
    NotifierProvider<
      HospitalSearchNotifier,
      AsyncValue<Paginated<HospitalSummary>>
    >(HospitalSearchNotifier.new);

class HospitalSearchNotifier
    extends Notifier<AsyncValue<Paginated<HospitalSummary>>> {
  Future<void>? _refreshFuture;
  bool _loadingMore = false;
  late HospitalFilters _filters;
  late String _cacheKey;

  @override
  AsyncValue<Paginated<HospitalSummary>> build() {
    _filters = ref.watch(hospitalFiltersProvider);
    _cacheKey = 'search:${_filters.cacheKey}:1:${ApiConstants.defaultPageSize}';

    final cached = ref.read(hospitalCacheProvider).read(_cacheKey);
    ref.listen(isOnlineProvider, (previous, next) {
      if (next.value == true && previous?.value != true) {
        unawaited(refresh());
      }
    });

    if (cached == null) {
      scheduleMicrotask(() {
        if (ref.mounted) unawaited(refresh());
      });
      return const AsyncValue.loading();
    }

    if (!cached.isFresh) {
      scheduleMicrotask(() {
        if (ref.mounted) unawaited(refresh());
      });
    }
    return AsyncValue.data(cached.page);
  }

  Future<void> refresh() {
    final inFlight = _refreshFuture;
    if (inFlight != null) return inFlight;

    final future = _runRefresh();
    _refreshFuture = future;
    unawaited(
      future.whenComplete(() {
        if (identical(_refreshFuture, future)) _refreshFuture = null;
      }),
    );
    return future;
  }

  Future<void> _runRefresh() async {
    final filters = _filters;
    final distanceMode = filters.sort == 'distance';
    try {
      final result = await ref
          .read(hospitalsRepositoryProvider)
          .search(
            search: filters.search,
            city: filters.city,
            governorate: filters.governorate,
            availableOnly: filters.availableOnly,
            sort: filters.sort,
            page: 1,
            perPage: distanceMode ? 50 : ApiConstants.defaultPageSize,
          );
      state = AsyncValue.data(result);
      unawaited(ref.read(hospitalCacheProvider).write(_cacheKey, result));
    } catch (error, stack) {
      // Never throw away already visible results when a refresh fails.
      if (state.value == null) state = AsyncValue.error(error, stack);
    }
  }

  Future<void> loadMore() async {
    if (_loadingMore) return;
    final current = state.value;
    if (current == null || !current.hasMore || current.items.isEmpty) return;

    _loadingMore = true;
    final filters = _filters;
    final requestedPage = current.currentPage + 1;
    try {
      final result = await ref
          .read(hospitalsRepositoryProvider)
          .search(
            search: filters.search,
            city: filters.city,
            governorate: filters.governorate,
            availableOnly: filters.availableOnly,
            sort: filters.sort,
            page: requestedPage,
            perPage: ApiConstants.defaultPageSize,
          );

      // A filter change rebuilds this notifier; ignore the stale response.
      final updated = state.value;
      if (updated == null || updated.currentPage != current.currentPage) return;

      final merged = Paginated<HospitalSummary>(
        items: [...updated.items, ...result.items],
        currentPage: result.currentPage,
        perPage: result.perPage,
        total: result.total,
        lastPage: result.lastPage,
      );
      state = AsyncValue.data(merged);
      unawaited(ref.read(hospitalCacheProvider).write(_cacheKey, merged));
    } catch (error, stack) {
      if (state.value == null) state = AsyncValue.error(error, stack);
    } finally {
      _loadingMore = false;
    }
  }
}

/// A stable, small selection for the home screen. The API is the source of
/// truth: no availability or rating is invented client-side.
final homeHospitalsProvider =
    NotifierProvider<
      HomeHospitalsNotifier,
      AsyncValue<Paginated<HospitalSummary>>
    >(HomeHospitalsNotifier.new);

class HomeHospitalsNotifier
    extends Notifier<AsyncValue<Paginated<HospitalSummary>>> {
  static const String _cacheKey = 'home:all:6';

  Future<void>? _refreshFuture;

  @override
  AsyncValue<Paginated<HospitalSummary>> build() {
    final cached = ref.read(hospitalCacheProvider).read(_cacheKey);
    ref.listen(isOnlineProvider, (previous, next) {
      if (next.value == true && previous?.value != true) {
        unawaited(refresh());
      }
    });

    if (cached == null) {
      scheduleMicrotask(() {
        if (ref.mounted) unawaited(refresh());
      });
      return const AsyncValue.loading();
    }

    if (!cached.isFresh) {
      scheduleMicrotask(() {
        if (ref.mounted) unawaited(refresh());
      });
    }
    return AsyncValue.data(cached.page);
  }

  Future<void> refresh() {
    final inFlight = _refreshFuture;
    if (inFlight != null) return inFlight;

    final future = _runRefresh();
    _refreshFuture = future;
    unawaited(
      future.whenComplete(() {
        if (identical(_refreshFuture, future)) _refreshFuture = null;
      }),
    );
    return future;
  }

  Future<void> _runRefresh() async {
    try {
      final result = await ref
          .read(hospitalsRepositoryProvider)
          .search(page: 1, perPage: 6);
      state = AsyncValue.data(result);
      unawaited(ref.read(hospitalCacheProvider).write(_cacheKey, result));
    } catch (error, stack) {
      if (state.value == null) state = AsyncValue.error(error, stack);
    }
  }
}

/// Wide, cached list used by Nearby and Saved refresh. The API caps per_page
/// at 50, which comfortably covers the current public directory.
final allHospitalsProvider =
    NotifierProvider<
      AllHospitalsNotifier,
      AsyncValue<Paginated<HospitalSummary>>
    >(AllHospitalsNotifier.new);

class AllHospitalsNotifier
    extends Notifier<AsyncValue<Paginated<HospitalSummary>>> {
  static const String _cacheKey = 'all:50';

  Future<void>? _refreshFuture;

  @override
  AsyncValue<Paginated<HospitalSummary>> build() {
    final cached = ref.read(hospitalCacheProvider).read(_cacheKey);
    ref.listen(isOnlineProvider, (previous, next) {
      if (next.value == true && previous?.value != true) {
        unawaited(refresh());
      }
    });

    if (cached == null) {
      scheduleMicrotask(() {
        if (ref.mounted) unawaited(refresh());
      });
      return const AsyncValue.loading();
    }
    if (!cached.isFresh) {
      scheduleMicrotask(() {
        if (ref.mounted) unawaited(refresh());
      });
    }
    return AsyncValue.data(cached.page);
  }

  Future<void> refresh() {
    final inFlight = _refreshFuture;
    if (inFlight != null) return inFlight;
    final future = _runRefresh();
    _refreshFuture = future;
    unawaited(
      future.whenComplete(() {
        if (identical(_refreshFuture, future)) _refreshFuture = null;
      }),
    );
    return future;
  }

  Future<void> _runRefresh() async {
    try {
      final result = await ref
          .read(hospitalsRepositoryProvider)
          .search(page: 1, perPage: 50);
      state = AsyncValue.data(result);
      unawaited(ref.read(hospitalCacheProvider).write(_cacheKey, result));
    } catch (error, stack) {
      if (state.value == null) state = AsyncValue.error(error, stack);
    }
  }
}

/// Detail pages use the same stale-while-revalidate behavior as the lists.
final hospitalDetailProvider =
    NotifierProvider.family<
      HospitalDetailNotifier,
      AsyncValue<HospitalSummary>,
      int
    >(HospitalDetailNotifier.new);

class HospitalDetailNotifier extends Notifier<AsyncValue<HospitalSummary>> {
  HospitalDetailNotifier(this.hospitalId);

  final int hospitalId;

  Future<void>? _refreshFuture;

  @override
  AsyncValue<HospitalSummary> build() {
    final cached = ref.read(hospitalCacheProvider).readDetail(hospitalId);
    ref.listen(isOnlineProvider, (previous, next) {
      if (next.value == true && previous?.value != true) {
        unawaited(refresh());
      }
    });

    if (cached == null) {
      scheduleMicrotask(() {
        if (ref.mounted) unawaited(refresh());
      });
      return const AsyncValue.loading();
    }

    if (!cached.isFresh) {
      scheduleMicrotask(() {
        if (ref.mounted) unawaited(refresh());
      });
    }
    return AsyncValue.data(cached.hospital);
  }

  Future<void> refresh() {
    final inFlight = _refreshFuture;
    if (inFlight != null) return inFlight;

    final future = _runRefresh();
    _refreshFuture = future;
    unawaited(
      future.whenComplete(() {
        if (identical(_refreshFuture, future)) _refreshFuture = null;
      }),
    );
    return future;
  }

  Future<void> _runRefresh() async {
    try {
      final hospital = await ref
          .read(hospitalsRepositoryProvider)
          .detail(hospitalId);
      state = AsyncValue.data(hospital);
      unawaited(
        ref.read(hospitalCacheProvider).writeDetail(hospitalId, hospital),
      );
    } catch (error, stack) {
      if (state.value == null) state = AsyncValue.error(error, stack);
    }
  }
}
