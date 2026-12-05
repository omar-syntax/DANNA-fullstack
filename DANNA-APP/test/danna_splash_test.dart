// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:danna_app/core/widgets/danna_splash.dart';

void main() {
  testWidgets('shows the animated brand logo on a white background', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: DannaSplashScreen()));

    expect(find.byType(Image), findsOneWidget);
    expect(
      tester
          .widget<ColoredBox>(
            find.byKey(const ValueKey<String>('danna-splash-background')),
          )
          .color,
      Colors.white,
    );

    await tester.pump(const Duration(milliseconds: 1500));
    expect(tester.takeException(), isNull);
  });
}
