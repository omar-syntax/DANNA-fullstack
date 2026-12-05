import 'dart:math' as math;

/// Geographic helpers used by the nearby hospitals workflow.
abstract final class Geo {
  static const double _earthRadiusKm = 6371.0088;

  /// Great-circle distance in kilometres between two coordinates.
  static double distanceKm(double lat1, double lon1, double lat2, double lon2) {
    final dLat = _radians(lat2 - lat1);
    final dLon = _radians(lon2 - lon1);
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_radians(lat1)) *
            math.cos(_radians(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return _earthRadiusKm * c;
  }

  static String formatKm(double km) {
    if (!km.isFinite || km < 0) return '';
    if (km < 1) return '${(km * 1000).round()} m';
    if (km < 10) return '${km.toStringAsFixed(1)} km';
    return '${km.round()} km';
  }

  static double _radians(double degrees) => degrees * math.pi / 180;
}
