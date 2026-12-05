// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:danna_app/core/widgets/open_street_map.dart';

void main() {
  testWidgets('uses OSM tiles with the app user agent and limited prefetch', (
    tester,
  ) async {
    late TileLayer tileLayer;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            tileLayer =
                const OpenStreetMapTileLayer().build(context) as TileLayer;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(tileLayer.urlTemplate, openStreetMapTileUrl);
    expect(
      tileLayer.tileProvider.headers['User-Agent'],
      'flutter_map (com.danna.eg)',
    );
    expect(tileLayer.panBuffer, 0);
  });

  testWidgets('shows OpenStreetMap attribution', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: OpenStreetMapAttribution()),
    );

    expect(find.text(openStreetMapAttributionText), findsOneWidget);
  });
}
