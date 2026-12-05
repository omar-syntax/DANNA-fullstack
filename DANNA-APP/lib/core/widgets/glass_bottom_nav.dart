import 'dart:ui';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_decorations.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';

class NavItemData {
  const NavItemData({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.iconAsset,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String? iconAsset;
}

/// Floating glass navigation bar with a single active-icon bubble that glides
/// between destinations.
///
/// The widget is deliberately shrink-wrapped vertically: it is placed at the
/// bottom of the shell and must never expand to fill the screen. Horizontal
/// centering is handled by an [Align] with `heightFactor: 1`, which keeps the
/// bar at the bottom on phones and tablets alike.
class CustomBottomNavigationBar extends StatelessWidget {
  const CustomBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<NavItemData> items;

  static const double _bubbleSize = 44;
  static const double _barPadding = 6;
  static const double _barRadius = 28;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final duration = AppMotion.effective(context, AppMotion.standard);
    final activeIndex = currentIndex.clamp(0, items.length - 1);

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: AppSpacing.navigationBottomGap),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Align(
          alignment: Alignment.bottomCenter,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.navigationMaxWidth,
            ),
            child: SizedBox(
              height: AppSpacing.navigationBarHeight,
              width: double.infinity,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final itemWidth =
                      (width - (_barPadding * 2 + 2)) / items.length;
                  final bubbleStart =
                      1 +
                      _barPadding +
                      itemWidth * activeIndex +
                      (itemWidth - _bubbleSize) / 2;

                  return Stack(
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(_barRadius),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(
                              sigmaX: reduceMotion ? 0 : 22,
                              sigmaY: reduceMotion ? 0 : 22,
                            ),
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: AlignmentDirectional.topStart,
                                  end: AlignmentDirectional.bottomEnd,
                                  colors: <Color>[
                                    Colors.white.withValues(alpha: 0.82),
                                    Colors.white.withValues(alpha: 0.52),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(_barRadius),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.92),
                                ),
                                boxShadow: AppDecorations.floatingShadow,
                              ),
                              padding: const EdgeInsets.all(_barPadding),
                              child: Row(
                                children: <Widget>[
                                  for (
                                    var index = 0;
                                    index < items.length;
                                    index++
                                  )
                                    Expanded(
                                      child: _NavItem(
                                        data: items[index],
                                        selected: index == activeIndex,
                                        duration: duration,
                                        onTap: () => onTap(index),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      AnimatedPositionedDirectional(
                        duration: duration,
                        curve: AppMotion.moveCurve,
                        start: bubbleStart,
                        top: 2,
                        width: _bubbleSize,
                        height: _bubbleSize,
                        child: IgnorePointer(
                          child: _ActiveBubble(
                            item: items[activeIndex],
                            duration: duration,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActiveBubble extends StatelessWidget {
  const _ActiveBubble({required this.item, required this.duration});

  final NavItemData item;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.tealGradient,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.34),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: Curves.easeOutBack,
        switchOutCurve: Curves.easeIn,
        child: item.iconAsset == null
            ? Icon(
                item.selectedIcon,
                key: ValueKey<IconData>(item.selectedIcon),
                size: 22,
                color: Colors.white,
              )
            : Image.asset(
                item.iconAsset!,
                key: ValueKey<String>(item.iconAsset!),
                width: 23,
                height: 23,
                fit: BoxFit.contain,
              ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.data,
    required this.selected,
    required this.duration,
    required this.onTap,
  });

  final NavItemData data;
  final bool selected;
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconColor = AppColors.navy.withValues(alpha: 0.62);
    final labelColor = selected
        ? AppColors.primary
        : AppColors.navy.withValues(alpha: 0.68);

    return Semantics(
      selected: selected,
      button: true,
      label: data.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              SizedBox(
                height: 38,
                child: Center(
                  child: selected
                      ? const SizedBox.shrink()
                      : data.iconAsset == null
                      ? Icon(data.icon, size: 21, color: iconColor)
                      : Image.asset(
                          data.iconAsset!,
                          width: 22,
                          height: 22,
                          fit: BoxFit.contain,
                        ),
                ),
              ),
              const SizedBox(height: 1),
              SizedBox(
                height: 13,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: AnimatedDefaultTextStyle(
                    duration: duration,
                    style:
                        (theme.textTheme.labelSmall ??
                                const TextStyle(fontSize: 10.5))
                            .copyWith(
                              color: labelColor,
                              fontWeight: selected
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              fontSize: 10.5,
                              height: 1,
                              letterSpacing:
                                  Directionality.of(context) ==
                                      TextDirection.rtl
                                  ? 0
                                  : null,
                            ),
                    child: Text(data.label, maxLines: 1),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
