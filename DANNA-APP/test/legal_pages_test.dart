// ignore_for_file: deprecated_member_use
import 'package:danna_app/core/theme/app_motion.dart';
import 'package:danna_app/core/theme/app_theme.dart';
import 'package:danna_app/features/profile/presentation/legal_page.dart';
import 'package:danna_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  const widths = <double>[320, 390];

  for (final locale in const <Locale>[Locale('en'), Locale('ar')]) {
    for (final kind in const <String>['privacy', 'terms']) {
      final isPrivacy = kind == 'privacy';

      testWidgets('$kind page renders its full structure '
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
              home: LegalPage(
                key: ValueKey<String>('$kind-$width'),
                kind: kind,
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(
            find.text(isPrivacy ? l10n.privacyTitle : l10n.termsTitle),
            findsOneWidget,
          );
          expect(
            find.byKey(const ValueKey<String>('legal-hero')),
            findsOneWidget,
          );
          expect(
            find.byKey(const ValueKey<String>('legal-pending')),
            findsOneWidget,
          );

          final sections = isPrivacy ? 10 : 11;
          for (var index = 1; index <= sections; index++) {
            expect(
              find.byKey(ValueKey<String>('legal-section-$index')),
              findsOneWidget,
              reason:
                  'Section $index is missing at ${width}px '
                  '(${locale.languageCode}).',
            );
          }

          expect(
            find.text(
              isPrivacy ? l10n.privacyIntroTitle : l10n.termsIntroTitle,
            ),
            findsOneWidget,
          );
          expect(
            find.text(
              isPrivacy ? l10n.privacyContactTitle : l10n.termsContactTitle,
            ),
            findsOneWidget,
          );
          expect(find.text(l10n.legalUpdated), findsWidgets);
          expect(
            tester.takeException(),
            isNull,
            reason: '$kind overflowed at ${width}px (${locale.languageCode})',
          );
        }

        await tester.pumpWidget(const SizedBox.shrink());
      });
    }
  }

  testWidgets('the app theme uses the branded fade-and-lift transition', (
    tester,
  ) async {
    final theme = AppTheme.light(const Locale('en'));
    for (final platform in const <TargetPlatform>[
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.macOS,
      TargetPlatform.windows,
      TargetPlatform.linux,
      TargetPlatform.fuchsia,
    ]) {
      expect(
        theme.pageTransitionsTheme.builders[platform],
        isA<DannaPageTransitionsBuilder>(),
      );
    }
  });

  testWidgets('legal page pushes and pops with the app transition intact', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 900);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    final router = GoRouter(
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => context.push('/legal/privacy'),
                child: const Text('open-legal'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/legal/:kind',
          builder: (_, state) =>
              LegalPage(kind: state.pathParameters['kind'] ?? 'privacy'),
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

    await tester.tap(find.text('open-legal'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));

    expect(find.byType(LegalPage), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text(l10n.privacyTitle), findsOneWidget);

    await tester.tap(find.byTooltip(l10n.back));
    await tester.pumpAndSettle();

    expect(find.text('open-legal'), findsOneWidget);
    expect(find.byType(LegalPage), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
