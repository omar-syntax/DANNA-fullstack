// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// DANNA brand palette.
///
/// Deep navy anchors typography and navigation, teal and cyan carry the
/// calming clinical accent, and soft gold adds a warm human touch.
abstract final class AppColors {
  static const Color primary = Color(0xFF078B8B);
  static const Color primaryDeep = Color(0xFF056B6D);
  static const Color primarySoft = Color(0xFFE5F6F3);
  static const Color primaryMint = Color(0xFF58C7D5);

  static const Color navy = Color(0xFF102F50);
  static const Color navyLight = Color(0xFF294B69);
  static const Color navySoft = Color(0xFFE7EEF3);

  static const Color accent = Color(0xFF58C7D5);
  static const Color accentSoft = Color(0xFFE8F7F8);
  static const Color brandBlue = Color(0xFF58C7D5);
  static const Color aqua = Color(0xFF078B8B);

  static const Color gold = Color(0xFFF4C66A);
  static const Color goldSoft = Color(0xFFFDF3D9);

  static const Color success = Color(0xFF1F9D6B);
  static const Color successSoft = Color(0xFFE5F7EF);
  static const Color warning = Color(0xFFD98A1F);
  static const Color warningSoft = Color(0xFFFDF2DF);
  static const Color danger = Color(0xFFD94A4A);
  static const Color dangerSoft = Color(0xFFFDECEC);
  static const Color info = Color(0xFF2F7EC4);
  static const Color infoSoft = Color(0xFFE8F2FC);

  static const Color gray50 = Color(0xFFF7FAFC);
  static const Color gray100 = Color(0xFFF0F5F8);
  static const Color gray200 = Color(0xFFE3EDF3);
  static const Color gray300 = Color(0xFFCBD9E3);
  static const Color gray400 = Color(0xFFA3B6C4);
  static const Color gray500 = Color(0xFF71879A);
  static const Color gray600 = Color(0xFF576D80);
  static const Color gray700 = Color(0xFF3E5568);
  static const Color gray800 = Color(0xFF273E52);
  static const Color gray900 = Color(0xFF102F50);

  static const Color surface = Colors.white;
  static const Color surfaceMuted = Color(0xFFF0F7F7);
  static const Color background = Color(0xFFF4F9FA);
  static const Color darkSurface = Color(0xFF18354E);
  static const Color darkBackground = Color(0xFF0B1E2E);

  static const Color border = Color(0xFFEDF3F5);
  static const Color onPrimary = Colors.white;
  static const Color onSurface = navy;
  static const Color onSurfaceMuted = Color(0xFF5D7389);

  static const Color statusPending = warning;
  static const Color statusInfo = info;
  static const Color statusAccepted = success;
  static const Color statusRejected = danger;
  static const Color statusCancelled = danger;
  static const Color statusCompleted = primary;

  static const LinearGradient tealGradient = LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: <Color>[primary, primaryMint],
  );

  static const LinearGradient deepGradient = LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: <Color>[navy, primary, primaryMint],
  );

  static const LinearGradient softHeroGradient = LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: <Color>[background, primarySoft, accentSoft],
  );

  static const MaterialColor tealSwatch = MaterialColor(
    0xFF078B8B,
    <int, Color>{
      50: Color(0xFFF1FAF9),
      100: primarySoft,
      200: Color(0xFFBFE8E4),
      300: Color(0xFF8BD3CE),
      400: Color(0xFF55B9B3),
      500: primary,
      600: primary,
      700: primaryDeep,
      800: Color(0xFF075257),
      900: navy,
    },
  );

  static ColorScheme get lightColorScheme => ColorScheme.fromSeed(
    seedColor: primary,
    brightness: Brightness.light,
    primary: primary,
    onPrimary: onPrimary,
    primaryContainer: primarySoft,
    onPrimaryContainer: primaryDeep,
    secondary: navy,
    onSecondary: Colors.white,
    secondaryContainer: navySoft,
    onSecondaryContainer: navy,
    tertiary: accent,
    onTertiary: navy,
    tertiaryContainer: accentSoft,
    onTertiaryContainer: navy,
    error: danger,
    onError: Colors.white,
    surface: surface,
    onSurface: onSurface,
    onSurfaceVariant: onSurfaceMuted,
    outline: gray400,
    outlineVariant: border,
    shadow: navy,
    scrim: navy,
    inverseSurface: navy,
    onInverseSurface: gray50,
    inversePrimary: primaryMint,
    surfaceTint: primary,
  );

  static ColorScheme get darkColorScheme => ColorScheme.fromSeed(
    seedColor: primary,
    brightness: Brightness.dark,
    primary: primaryMint,
    onPrimary: navy,
    primaryContainer: primaryDeep,
    onPrimaryContainer: primarySoft,
    secondary: primaryMint,
    onSecondary: navy,
    secondaryContainer: navyLight,
    onSecondaryContainer: Colors.white,
    tertiary: accent,
    onTertiary: navy,
    tertiaryContainer: Color(0xFF164E63),
    onTertiaryContainer: Colors.white,
    error: Color(0xFFF08A8A),
    onError: Color(0xFF450A0A),
    surface: darkSurface,
    onSurface: gray50,
    onSurfaceVariant: gray400,
    outline: gray600,
    outlineVariant: gray700,
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: gray100,
    onInverseSurface: gray900,
    inversePrimary: primary,
    surfaceTint: primaryMint,
  );
}
