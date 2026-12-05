import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/locale_controller.dart';
import '../data/location_service.dart';

final locationServiceProvider = Provider<LocationService>(
  (ref) => const LocationService(),
);

enum LocationStatus { idle, loading, ready, error }

class LocationState {
  const LocationState({
    this.status = LocationStatus.idle,
    this.location,
    this.failure,
  });

  final LocationStatus status;
  final UserLocation? location;
  final LocationFailureKind? failure;

  bool get isLoading => status == LocationStatus.loading;
  bool get hasLocation => status == LocationStatus.ready && location != null;

  LocationState copyWith({
    LocationStatus? status,
    UserLocation? location,
    LocationFailureKind? failure,
    bool clearFailure = false,
    bool clearLocation = false,
  }) => LocationState(
    status: status ?? this.status,
    location: clearLocation ? null : (location ?? this.location),
    failure: clearFailure ? null : (failure ?? this.failure),
  );
}

final currentLocationProvider =
    NotifierProvider<CurrentLocationNotifier, LocationState>(
      CurrentLocationNotifier.new,
    );

class CurrentLocationNotifier extends Notifier<LocationState> {
  Future<void>? _inFlight;

  @override
  LocationState build() => const LocationState();

  /// Requests permission (when allowed) and reads the device GPS position.
  Future<bool> locate({bool requestPermission = true}) {
    final inFlight = _inFlight;
    if (inFlight != null) return inFlight.then((_) => state.hasLocation);

    final future = _runLocate(requestPermission: requestPermission);
    _inFlight = future;
    return future.whenComplete(() => _inFlight = null);
  }

  Future<bool> _runLocate({required bool requestPermission}) async {
    state = const LocationState(status: LocationStatus.loading);
    try {
      final location = await ref
          .read(locationServiceProvider)
          .current(
            requestPermission: requestPermission,
            languageCode: ref.read(locationLanguageProvider),
          );
      state = LocationState(status: LocationStatus.ready, location: location);
      return true;
    } on LocationFailure catch (failure) {
      state = LocationState(
        status: LocationStatus.error,
        failure: failure.kind,
        location: state.location,
      );
      return false;
    } catch (_) {
      state = const LocationState(
        status: LocationStatus.error,
        failure: LocationFailureKind.unavailable,
      );
      return false;
    }
  }

  /// Lets the user search for a place by name when GPS is unavailable or they
  /// want to explore another area.
  Future<bool> useAddress(String query, {String languageCode = 'en'}) async {
    state = state.copyWith(status: LocationStatus.loading, clearFailure: true);
    try {
      final location = await ref
          .read(locationServiceProvider)
          .fromAddress(query, languageCode: languageCode);
      state = LocationState(status: LocationStatus.ready, location: location);
      return true;
    } on LocationFailure catch (failure) {
      state = state.copyWith(
        status: LocationStatus.error,
        failure: failure.kind,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        status: LocationStatus.error,
        failure: LocationFailureKind.unavailable,
      );
      return false;
    }
  }

  /// Applies a location chosen on the map and resolves a human-readable label
  /// from the platform geocoder. The coordinates are never invented; they are
  /// the map camera centre at the moment of confirmation.
  Future<bool> useCoordinates({
    required double latitude,
    required double longitude,
    required String languageCode,
  }) async {
    state = state.copyWith(status: LocationStatus.loading, clearFailure: true);
    try {
      final location = await ref
          .read(locationServiceProvider)
          .fromCoordinates(latitude, longitude, languageCode: languageCode);
      state = LocationState(status: LocationStatus.ready, location: location);
      return true;
    } on LocationFailure catch (failure) {
      state = state.copyWith(
        status: LocationStatus.error,
        failure: failure.kind,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        status: LocationStatus.error,
        failure: LocationFailureKind.unavailable,
      );
      return false;
    }
  }

  void clear() => state = const LocationState();

  Future<void> openSettings() async {
    final service = ref.read(locationServiceProvider);
    if (state.failure == LocationFailureKind.permissionPermanentlyDenied) {
      await service.openAppSettings();
    } else {
      await service.openLocationSettings();
    }
  }
}

/// Language used for reverse geocoding follows the app locale.
final locationLanguageProvider = Provider<String>(
  (ref) => ref.watch(localeProvider).languageCode,
);
