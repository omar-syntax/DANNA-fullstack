// ignore_for_file: deprecated_member_use
import 'package:danna_app/core/theme/app_theme.dart';
import 'package:danna_app/features/hospitals/presentation/home_page.dart';
import 'package:danna_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  const widths = <double>[320, 390, 430, 800];

  for (final locale in const <Locale>[Locale('en'), Locale('ar')]) {
    testWidgets('Home shows the hero and exactly five feature cards '
        '(${locale.languageCode})', (tester) async {
      final l10n = await AppLocalizations.delegate.load(locale);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final width in widths) {
        tester.view.physicalSize = Size(width, 900);
        await tester.pumpWidget(
          MaterialApp(
            locale: locale,
            theme: AppTheme.light(locale),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HomePage(key: ValueKey<String>('home-$width')),
          ),
        );
        await tester.pump(const Duration(seconds: 1));

        expect(find.byType(HomePage), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('home-hero-image')),
          findsOneWidget,
          reason: 'The hero photograph must be present.',
        );
        expect(find.text(l10n.homeHeroTitle), findsOneWidget);
        expect(find.text(l10n.homeExploreCare), findsOneWidget);
        expect(find.text(l10n.homeQuickAccess.toUpperCase()), findsOneWidget);

        for (final card in const <String>[
          'home-card-hospitals',
          'home-card-doctors',
          'home-card-community',
          'home-card-articles',
          'home-card-store',
        ]) {
          expect(find.byKey(ValueKey<String>(card)), findsOneWidget);
          expect(
            find.byKey(ValueKey<String>('$card-image')),
            findsOneWidget,
            reason: 'The $card card must include its own image visual.',
          );
        }

        expect(find.text(l10n.homeHospitalsNurseries), findsOneWidget);
        expect(find.text(l10n.homeDoctors), findsOneWidget);
        expect(find.text(l10n.homeCommunity), findsOneWidget);
        expect(find.text(l10n.homeStore), findsOneWidget);
        expect(find.text(l10n.homeArticles), findsOneWidget);
        expect(find.text(l10n.homeTrustNote), findsOneWidget);

        final direction = Directionality.of(
          tester.element(
            find.byKey(const ValueKey<String>('home-card-hospitals')),
          ),
        );
        expect(
          direction,
          locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        );

        expect(
          tester.takeException(),
          isNull,
          reason: 'Home overflowed at ${width}px (${locale.languageCode})',
        );
      }

      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('every Home card opens its own destination', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 1500);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const destinations = <String, String>{
      'hospitals': '/hospitals',
      'doctors': '/doctors',
      'community': '/community',
      'articles': '/articles',
      'store': '/store',
    };
    final router = GoRouter(
      routes: <RouteBase>[
        GoRoute(path: '/', builder: (_, _) => const HomePage()),
        for (final entry in destinations.entries)
          GoRoute(
            path: entry.value,
            builder: (_, _) =>
                Scaffold(body: Center(child: Text('${entry.key}-stub'))),
          ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(
        locale: const Locale('en'),
        theme: AppTheme.light(const Locale('en')),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    for (final entry in destinations.entries) {
      final card = find.byKey(ValueKey<String>('home-card-${entry.key}'));
      await tester.ensureVisible(card);
      await tester.pumpAndSettle();
      await tester.tap(card);
      await tester.pumpAndSettle();

      expect(
        find.text('${entry.key}-stub'),
        findsOneWidget,
        reason: 'The ${entry.key} card must open ${entry.value}.',
      );

      router.go('/');
      await tester.pumpAndSettle();
    }

    expect(tester.takeException(), isNull);
  });
}
