// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/models/hospital.dart';

Uri? hospitalDirectionsUri(HospitalSummary hospital) {
  if (hospital.hasCoordinates) {
    return Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
      '&destination=${hospital.latitude},${hospital.longitude}',
    );
  }
  final fallback = hospital.locationUrl.trim();
  if (fallback.isEmpty) return null;
  final parsed = Uri.tryParse(
    fallback.contains('://') ? fallback : 'https://$fallback',
  );
  if (parsed == null || !const {'http', 'https'}.contains(parsed.scheme)) {
    return null;
  }
  return parsed;
}

Uri? hospitalMapUri(HospitalSummary hospital) {
  if (hospital.hasCoordinates) {
    return Uri.parse(
      'https://www.google.com/maps/search/?api=1'
      '&query=${hospital.latitude},${hospital.longitude}',
    );
  }
  final fallback = hospital.locationUrl.trim();
  if (fallback.isEmpty) return null;
  final parsed = Uri.tryParse(
    fallback.contains('://') ? fallback : 'https://$fallback',
  );
  if (parsed == null || !const {'http', 'https'}.contains(parsed.scheme)) {
    return null;
  }
  return parsed;
}

/// Launches an external maps link and returns false when no handler exists.
Future<bool> launchHospitalLink(BuildContext context, Uri? uri) async {
  if (uri == null) return false;
  try {
    if (!await canLaunchUrl(uri)) return false;
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}
