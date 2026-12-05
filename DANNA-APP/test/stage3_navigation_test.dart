// ignore_for_file: deprecated_member_use
import 'package:danna_app/core/widgets/glass_bottom_nav.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('glass navigation exposes all five Stage 3 destinations', (
    tester,
  ) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: MaterialApp(
          home: Scaffold(
            bottomNavigationBar: CustomBottomNavigationBar(
              currentIndex: 2,
              onTap: (_) {},
              items: const <NavItemData>[
                NavItemData(
                  label: 'Home',
                  icon: Icons.home_outlined,
                  selectedIcon: Icons.home_rounded,
                  iconAsset: 'assets/images/danna_logo.png',
                ),
                NavItemData(
                  label: 'Explore',
                  icon: Icons.search_rounded,
                  selectedIcon: Icons.search_rounded,
                ),
                NavItemData(
                  label: 'Community',
                  icon: Icons.groups_outlined,
                  selectedIcon: Icons.groups_rounded,
                ),
                NavItemData(
                  label: 'Store',
                  icon: Icons.shopping_bag_outlined,
                  selectedIcon: Icons.shopping_bag_rounded,
                ),
                NavItemData(
                  label: 'Profile',
                  icon: Icons.person_outline_rounded,
                  selectedIcon: Icons.person_rounded,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Community'), findsOneWidget);
    expect(find.text('Store'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
}
