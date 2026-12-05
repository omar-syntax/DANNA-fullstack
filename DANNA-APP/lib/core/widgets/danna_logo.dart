// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

class DannaMark extends StatelessWidget {
  const DannaMark({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(size * 0.04),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(size * 0.2),
    ),
    child: Image.asset(
      'assets/images/danna_logo.png',
      fit: BoxFit.contain,
      excludeFromSemantics: true,
    ),
  );
}

class DannaLogo extends StatelessWidget {
  const DannaLogo({
    super.key,
    this.light = false,
    this.showTagline = true,
    this.markSize = 42,
  });

  final bool light;
  final bool showTagline;
  final double markSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final isArabic = l10n.localeName == 'ar';
    final titleColor = light ? Colors.white : AppColors.navy;
    final taglineColor = light
        ? Colors.white.withValues(alpha: 0.82)
        : AppColors.onSurfaceMuted;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        DannaMark(size: markSize),
        const SizedBox(width: AppSpacing.sm + 2),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.appName,
                maxLines: 1,
                style:
                    (showTagline
                            ? theme.textTheme.headlineSmall
                            : theme.textTheme.titleLarge)
                        ?.copyWith(
                          color: titleColor,
                          fontWeight: FontWeight.w800,
                          letterSpacing: isArabic ? 0 : 1.8,
                          height: 1,
                        ),
              ),
              if (showTagline) ...<Widget>[
                const SizedBox(height: 5),
                Text(
                  AppLocalizations.of(context).brandTagline,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: taglineColor,
                    fontSize: 10.5,
                    letterSpacing: 0.1,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
