import 'dart:async';

import 'package:flutter/widgets.dart' show Locale;
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

enum LocationFailureKind {
  servicesDisabled,
  permissionDenied,
  permissionPermanentlyDenied,
  timeout,
  unavailable,
}

class LocationFailure implements Exception {
  const LocationFailure(this.kind);

  final LocationFailureKind kind;
}

class UserLocation {
  const UserLocation({
    required this.latitude,
    required this.longitude,
    required this.label,
    this.isManual = false,
  });

  final double latitude;
  final double longitude;
  final String label;
  final bool isManual;
}

/// Thin, testable wrapper around the platform geolocation and geocoding
/// plugins. No coordinate is ever fabricated: failures are surfaced to the UI.
class LocationService {
  const LocationService();

  Future<UserLocation> current({
    bool requestPermission = true,
    String languageCode = 'en',
  }) async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      throw const LocationFailure(LocationFailureKind.servicesDisabled);
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied && requestPermission) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationFailure(
        LocationFailureKind.permissionPermanentlyDenied,
      );
    }
    if (permission == LocationPermission.denied) {
      throw const LocationFailure(LocationFailureKind.permissionDenied);
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      final label = await _reverseGeocode(
        position.latitude,
        position.longitude,
        languageCode,
      );
      return UserLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        label: label,
      );
    } on LocationFailure {
      rethrow;
    } on TimeoutException {
      throw const LocationFailure(LocationFailureKind.timeout);
    } catch (_) {
      throw const LocationFailure(LocationFailureKind.unavailable);
    }
  }

  /// Builds a manual location from coordinates chosen on the map. The label
  /// comes from the platform reverse geocoder; when that service is
  /// unavailable the coordinates are still returned with an empty label.
  Future<UserLocation> fromCoordinates(
    double latitude,
    double longitude, {
    String languageCode = 'en',
  }) async {
    if (!latitude.isFinite ||
        !longitude.isFinite ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      throw const LocationFailure(LocationFailureKind.unavailable);
    }
    final label = await _reverseGeocode(latitude, longitude, languageCode);
    return UserLocation(
      latitude: latitude,
      longitude: longitude,
      label: label,
      isManual: true,
    );
  }

  Future<UserLocation> fromAddress(
    String query, {
    String languageCode = 'en',
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      throw const LocationFailure(LocationFailureKind.unavailable);
    }
    try {
      final matches = await Geocoding().locationFromAddress(
        trimmed,
        locale: Locale(languageCode),
      );
      if (matches.isEmpty) {
        throw const LocationFailure(LocationFailureKind.unavailable);
      }
      final match = matches.first;
      return UserLocation(
        latitude: match.latitude,
        longitude: match.longitude,
        label: trimmed,
        isManual: true,
      );
    } on LocationFailure {
      rethrow;
    } catch (_) {
      throw const LocationFailure(LocationFailureKind.unavailable);
    }
  }

  Future<void> openLocationSettings() => Geolocator.openLocationSettings();

  Future<void> openAppSettings() => Geolocator.openAppSettings();

  Future<String> _reverseGeocode(
    double latitude,
    double longitude,
    String languageCode,
  ) async {
    try {
      final marks = await Geocoding().placemarkFromCoordinates(
        latitude,
        longitude,
        locale: Locale(languageCode),
      );
      if (marks.isEmpty) return '';
      final mark = marks.first;
      final parts = <String?>[
        mark.street,
        mark.subLocality,
        mark.locality,
        mark.administrativeArea,
        mark.country,
      ];
      final seen = <String>{};
      final label = parts
          .map((part) => part?.trim() ?? '')
          .where((part) => part.isNotEmpty && seen.add(part))
          .join(', ');
      return label;
    } catch (_) {
      // Coordinates are still useful when the platform geocoder has no
      // network or no backend service available.
      return '';
    }
  }
}
