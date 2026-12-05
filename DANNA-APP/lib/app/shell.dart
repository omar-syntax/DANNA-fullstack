// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/glass_bottom_nav.dart';
import '../l10n/generated/app_localizations.dart';

/// Persistent main navigation. The four primary tabs mirror the product
/// structure while focused flows (hospitals, store, bookings, messages,
/// settings) open as full-screen routes above the shell.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  /// Tab indices in the order they were visited. Android back pops this stack
  /// before it is allowed to close the app, so leaving a tab returns to the
  /// page the user came from instead of exiting DANNA.
  final List<int> _branchHistory = <int>[];
  late int _currentIndex;
  DateTime? _lastBackAt;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.navigationShell.currentIndex;
  }

  @override
  void didUpdateWidget(covariant AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncBranchChange();
  }

  /// Records tab changes that happen outside [_onTap] (for example a redirect
  /// or a `context.go('/community')` call from inside a page).
  void _syncBranchChange() {
    final index = widget.navigationShell.currentIndex;
    if (index != _currentIndex) {
      _branchHistory.add(_currentIndex);
      _currentIndex = index;
    }
  }

  void _onTap(int index) {
    final current = widget.navigationShell.currentIndex;
    if (index != current) {
      _branchHistory.add(current);
      _currentIndex = index;
    }
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == current,
    );
  }

  void _handleSystemBack() {
    if (_branchHistory.isNotEmpty) {
      final target = _branchHistory.removeLast();
      _currentIndex = target;
      widget.navigationShell.goBranch(target);
      return;
    }

    final current = widget.navigationShell.currentIndex;
    if (current != 0) {
      _currentIndex = 0;
      widget.navigationShell.goBranch(0);
      return;
    }

    // At the home tab with no earlier page left. A single back press should
    // never drop the user out of the app, so ask for a second press instead.
    final now = DateTime.now();
    if (_lastBackAt != null &&
        now.difference(_lastBackAt!) <= const Duration(seconds: 2)) {
      SystemNavigator.pop();
      return;
    }

    _lastBackAt = now;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(l10n.pressBackAgainToExit),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return PopScope(
      // All system back gestures are handled here while the shell is the top
      // route. Full-screen routes pushed above the shell still pop normally.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handleSystemBack();
      },
      child: Scaffold(
        extendBody: true,
        body: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            widget.navigationShell,
            if (!keyboardOpen)
              Align(
                alignment: Alignment.bottomCenter,
                child: CustomBottomNavigationBar(
                  currentIndex: widget.navigationShell.currentIndex,
                  onTap: _onTap,
                  items: <NavItemData>[
                    NavItemData(
                      label: l10n.navHome,
                      icon: Icons.home_outlined,
                      selectedIcon: Icons.home_rounded,
                    ),
                    NavItemData(
                      label: l10n.navCommunity,
                      icon: Icons.groups_outlined,
                      selectedIcon: Icons.groups_rounded,
                    ),
                    NavItemData(
                      label: l10n.navExplore,
                      icon: Icons.explore_outlined,
                      selectedIcon: Icons.explore_rounded,
                    ),
                    NavItemData(
                      label: l10n.navProfile,
                      icon: Icons.person_outline_rounded,
                      selectedIcon: Icons.person_rounded,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
