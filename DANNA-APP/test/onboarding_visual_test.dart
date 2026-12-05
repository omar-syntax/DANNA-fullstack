// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:danna_app/features/auth/presentation/onboarding_page.dart';
import 'package:danna_app/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('onboarding follows the reference layout and slide flow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const OnboardingPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final pager = find.byType(PageView);
    expect(tester.getSize(pager).height, closeTo(523, 1));
    expect(find.text('لاقي الحضّانة المناسبة'), findsOneWidget);
    expect(find.text('تخطي'), findsOneWidget);
    expect(find.text('ابدئي الآن'), findsNothing);

    await tester.tap(find.text('متابعة'));
    await tester.pumpAndSettle();
    expect(find.text('أطباء وخدمات موثوقة'), findsOneWidget);

    await tester.tap(find.text('متابعة'));
    await tester.pumpAndSettle();
    expect(find.text('مجتمع ومحتوى توعوي'), findsOneWidget);
    expect(find.text('ابدئي الآن'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
