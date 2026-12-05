import 'package:danna_app/core/widgets/glass_bottom_nav.dart';
import 'package:danna_app/app/shell.dart';
import 'package:danna_app/l10n/generated/app_localizations.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('navigation fits a phone and selects every destination', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final paths = <String>['/', '/community', '/explore', '/profile'];
    final router = GoRouter(
      routes: <RouteBase>[
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => AppShell(navigationShell: shell),
          branches: <StatefulShellBranch>[
            for (var index = 0; index < paths.length; index++)
              StatefulShellBranch(
                routes: <RouteBase>[
                  GoRoute(
                    path: paths[index],
                    builder: (context, state) =>
                        Scaffold(body: Text('destination-$index')),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    final bar = find.byType(CustomBottomNavigationBar);
    expect(tester.getSize(bar).width, lessThanOrEqualTo(390));
    final barRect = tester.getRect(bar);
    expect(
      barRect.bottom,
      closeTo(844, 0.5),
      reason: 'The navigation bar must sit on the bottom edge.',
    );
    expect(
      barRect.top,
      greaterThan(844 ~/ 2),
      reason: 'The navigation bar must not float mid-screen.',
    );
    final localizations = AppLocalizations.of(
      tester.element(find.byType(AppShell)),
    );
    final labels = <String>[
      localizations.navHome,
      localizations.navCommunity,
      localizations.navExplore,
      localizations.navProfile,
    ];

    for (var index = 0; index < labels.length; index++) {
      await tester.tap(find.text(labels[index]));
      await tester.pumpAndSettle();
      expect(router.routerDelegate.currentConfiguration.uri.path, paths[index]);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.selected == true &&
              widget.properties.label == labels[index],
        ),
        findsOneWidget,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('navigation stays centered and fits tablets', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.rtl,
        child: MaterialApp(
          home: Scaffold(
            bottomNavigationBar: CustomBottomNavigationBar(
              currentIndex: 1,
              onTap: _ignoreTap,
              items: <NavItemData>[
                NavItemData(
                  label: 'الرئيسية',
                  icon: Icons.home_outlined,
                  selectedIcon: Icons.home_rounded,
                ),
                NavItemData(
                  label: 'المجتمع',
                  icon: Icons.groups_outlined,
                  selectedIcon: Icons.groups_rounded,
                ),
                NavItemData(
                  label: 'استكشف',
                  icon: Icons.explore_outlined,
                  selectedIcon: Icons.explore_rounded,
                ),
                NavItemData(
                  label: 'الملف الشخصي',
                  icon: Icons.person_outline_rounded,
                  selectedIcon: Icons.person_rounded,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final bar = tester.getSize(find.byType(CustomBottomNavigationBar));
    expect(bar.width, 1200);
    expect(find.byType(CustomBottomNavigationBar), findsOneWidget);
    expect(find.text('الملف الشخصي'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('navigation displays the supplied Danna logo asset', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: CustomBottomNavigationBar(
            currentIndex: 0,
            onTap: (_) {},
            items: const <NavItemData>[
              NavItemData(
                label: 'Home',
                icon: Icons.home_outlined,
                selectedIcon: Icons.home_rounded,
                iconAsset: 'assets/images/danna_logo.png',
              ),
              NavItemData(
                label: 'Search',
                icon: Icons.search_rounded,
                selectedIcon: Icons.search_rounded,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                'assets/images/danna_logo.png',
      ),
      findsOneWidget,
    );
  });
}

void _ignoreTap(int _) {}
