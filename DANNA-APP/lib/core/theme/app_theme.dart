import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_decorations.dart';
import 'app_motion.dart';
import 'app_spacing.dart';

abstract final class AppTheme {
  static ThemeData light(Locale locale) => _build(
    colorScheme: AppColors.lightColorScheme,
    isDark: false,
    locale: locale,
  );

  static ThemeData dark(Locale locale) => _build(
    colorScheme: AppColors.darkColorScheme,
    isDark: true,
    locale: locale,
  );

  static final ThemeData lightAr = light(const Locale('ar'));
  static final ThemeData darkAr = dark(const Locale('ar'));

  static ThemeData _build({
    required ColorScheme colorScheme,
    required bool isDark,
    required Locale locale,
  }) {
    final textTheme = _textTheme(colorScheme, locale);
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
    );
    final cardColor = isDark ? AppColors.darkSurface : AppColors.surface;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: 'Cairo',
      scaffoldBackgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.background,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        backgroundColor: isDark
            ? AppColors.darkBackground
            : AppColors.background,
        foregroundColor: colorScheme.onSurface,
        iconTheme: IconThemeData(color: colorScheme.onSurface, size: 24),
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: colorScheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: locale.languageCode == 'ar' ? 0 : -0.2,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? colorScheme.surfaceContainerHigh
            : const Color(0xFFF8FBFC),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),
        labelStyle: TextStyle(
          color: colorScheme.onSurfaceVariant,
          fontSize: 14,
        ),
        floatingLabelStyle: TextStyle(
          color: colorScheme.primary,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        hintStyle: TextStyle(
          color: colorScheme.onSurfaceVariant.withValues(alpha: 0.75),
          fontSize: 14,
        ),
        prefixIconColor: colorScheme.onSurfaceVariant,
        border: _fieldBorder(colorScheme.outlineVariant),
        enabledBorder: _fieldBorder(colorScheme.outlineVariant),
        focusedBorder: _fieldBorder(colorScheme.primary, width: 1.4),
        errorBorder: _fieldBorder(colorScheme.error),
        focusedErrorBorder: _fieldBorder(colorScheme.error, width: 1.5),
        disabledBorder: _fieldBorder(colorScheme.outlineVariant),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        shadowColor: AppColors.navy.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          disabledBackgroundColor: colorScheme.onSurface.withValues(
            alpha: 0.12,
          ),
          disabledForegroundColor: colorScheme.onSurface.withValues(
            alpha: 0.38,
          ),
          elevation: 0,
          shadowColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          disabledBackgroundColor: colorScheme.onSurface.withValues(
            alpha: 0.12,
          ),
          disabledForegroundColor: colorScheme.onSurface.withValues(
            alpha: 0.38,
          ),
          elevation: 0,
          shadowColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          disabledForegroundColor: colorScheme.onSurface.withValues(
            alpha: 0.38,
          ),
          side: BorderSide(color: colorScheme.primary.withValues(alpha: 0.35)),
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cardColor,
        modalBackgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        showDragHandle: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusXl),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: isDark
            ? colorScheme.surfaceContainerHighest
            : AppColors.surfaceMuted,
        selectedColor: colorScheme.primaryContainer,
        labelStyle: textTheme.labelMedium ?? const TextStyle(fontSize: 12),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        side: BorderSide(color: colorScheme.outlineVariant),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
        showCheckmark: false,
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        space: 1,
        thickness: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark
            ? colorScheme.surfaceContainerHigh
            : AppColors.navy,
        contentTextStyle:
            (textTheme.bodyMedium ?? const TextStyle(fontSize: 14)).copyWith(
              color: isDark ? colorScheme.onSurface : Colors.white,
            ),
        actionTextColor: AppColors.primaryMint,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        elevation: 2,
        insetPadding: const EdgeInsets.all(AppSpacing.lg),
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        iconColor: colorScheme.primary,
        titleTextStyle: textTheme.titleMedium,
        subtitleTextStyle: textTheme.bodySmall,
        minLeadingWidth: 40,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colorScheme.primary,
        linearTrackColor: colorScheme.primaryContainer,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: DannaPageTransitionsBuilder(),
          TargetPlatform.iOS: DannaPageTransitionsBuilder(),
          TargetPlatform.macOS: DannaPageTransitionsBuilder(),
          TargetPlatform.windows: DannaPageTransitionsBuilder(),
          TargetPlatform.linux: DannaPageTransitionsBuilder(),
          TargetPlatform.fuchsia: DannaPageTransitionsBuilder(),
        },
      ),
      extensions: const <ThemeExtension<dynamic>>[
        DannaSurfaces(
          cardShadow: AppDecorations.cardShadow,
          softShadow: AppDecorations.softShadow,
        ),
      ],
    );
  }

  static OutlineInputBorder _fieldBorder(Color color, {double width = 1.2}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );

  static TextTheme _textTheme(ColorScheme colorScheme, Locale locale) {
    final typography = Typography.material2021(
      colorScheme: colorScheme,
      platform: defaultTargetPlatform,
    );
    final base = colorScheme.brightness == Brightness.light
        ? typography.black
        : typography.white;
    final arabic = locale.languageCode == 'ar';

    return base.copyWith(
      displayLarge: TextStyle(
        fontSize: 40,
        fontWeight: FontWeight.w800,
        height: 1.08,
        letterSpacing: arabic ? 0 : -1.2,
      ),
      displayMedium: TextStyle(
        fontSize: 34,
        fontWeight: FontWeight.w800,
        height: 1.12,
        letterSpacing: arabic ? 0 : -0.8,
      ),
      displaySmall: TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.w800,
        height: 1.15,
        letterSpacing: arabic ? 0 : -0.6,
      ),
      headlineMedium: TextStyle(
        fontSize: 25,
        fontWeight: FontWeight.w800,
        height: arabic ? 1.35 : 1.2,
        letterSpacing: arabic ? 0 : -0.4,
      ),
      headlineSmall: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        height: arabic ? 1.4 : 1.25,
        letterSpacing: arabic ? 0 : -0.3,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        height: arabic ? 1.45 : 1.3,
        letterSpacing: arabic ? 0 : -0.2,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        height: arabic ? 1.5 : 1.35,
        letterSpacing: arabic ? 0 : -0.1,
      ),
      titleSmall: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        height: 1.4,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        height: arabic ? 1.7 : 1.5,
        color: colorScheme.onSurface,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        height: arabic ? 1.65 : 1.5,
        color: colorScheme.onSurface,
      ),
      bodySmall: TextStyle(
        fontSize: 12.5,
        height: arabic ? 1.6 : 1.45,
        color: colorScheme.onSurfaceVariant,
      ),
      labelLarge: TextStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w700,
        height: 1.3,
        letterSpacing: arabic ? 0 : 0.1,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: arabic ? 0 : 0.1,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: arabic ? 0 : 0.15,
      ),
    );
  }
}

@immutable
class DannaSurfaces extends ThemeExtension<DannaSurfaces> {
  const DannaSurfaces({required this.cardShadow, required this.softShadow});

  final List<BoxShadow> cardShadow;
  final List<BoxShadow> softShadow;

  @override
  DannaSurfaces copyWith({
    List<BoxShadow>? cardShadow,
    List<BoxShadow>? softShadow,
  }) => DannaSurfaces(
    cardShadow: cardShadow ?? this.cardShadow,
    softShadow: softShadow ?? this.softShadow,
  );

  @override
  DannaSurfaces lerp(ThemeExtension<DannaSurfaces>? other, double t) {
    if (other is! DannaSurfaces) return this;
    return t < 0.5 ? this : other;
  }
}
