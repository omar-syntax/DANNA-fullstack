// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

import '../theme/app_colors.dart';

const String openStreetMapTileUrl =
    'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
const String openStreetMapAttributionText = '© OpenStreetMap contributors';

class OpenStreetMapTileLayer extends StatelessWidget {
  const OpenStreetMapTileLayer({super.key});

  @override
  Widget build(BuildContext context) {
    return TileLayer(
      urlTemplate: openStreetMapTileUrl,
      userAgentPackageName: 'com.danna.eg',
      panBuffer: 0,
      keepBuffer: 1,
      maxZoom: 19,
    );
  }
}

class OpenStreetMapAttribution extends StatelessWidget {
  const OpenStreetMapAttribution({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: openStreetMapAttributionText,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(10),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x1A102A43),
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Text(
            openStreetMapAttributionText,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.navy,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
