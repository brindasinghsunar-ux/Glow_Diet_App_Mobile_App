import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class GlowColors {
  static const cream = Color(0xFFF6F0E6);
  static const ivory = Color(0xFFFBF7F1);
  static const card = Color(0xFFFFFCF8);
  static const pastel = Color(0xFFF6E7A8);
  static const gold = Color(0xFFD7A441);
  static const goldDeep = Color(0xFFB7862D);
  static const ink = Color(0xFF2C2416);
  static const brown = Color(0xFF4A3B2A);
  static const muted = Color(0xFF6F5E4C);
  static const line = Color(0xFFDED0BD);
  static const sage = Color(0xFF7E9474);
  static const clay = Color(0xFFC46B4A);
  static const blush = Color(0xFFF3E1D4);
}

class GlowScrollBehavior extends MaterialScrollBehavior {
  const GlowScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    if (getPlatform(context) == TargetPlatform.android) {
      return const ClampingScrollPhysics();
    }
    return super.getScrollPhysics(context);
  }

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    if (getPlatform(context) == TargetPlatform.android) return child;
    return super.buildOverscrollIndicator(context, child, details);
  }
}

class AppTheme {
  static ThemeData light() {
    final display = GoogleFonts.fraunces(color: GlowColors.ink);
    final body = GoogleFonts.nunito(color: GlowColors.brown);
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: GlowColors.cream,
      splashFactory: InkRipple.splashFactory,
      colorScheme: const ColorScheme.light(
        primary: GlowColors.goldDeep,
        onPrimary: Colors.white,
        secondary: GlowColors.pastel,
        onSecondary: GlowColors.ink,
        surface: GlowColors.card,
        onSurface: GlowColors.ink,
        error: GlowColors.clay,
      ),
    );
    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        displayLarge: display.copyWith(
          fontSize: 40,
          fontWeight: FontWeight.w600,
          height: 1.05,
          color: GlowColors.ink,
        ),
        displayMedium: display.copyWith(
          fontSize: 32,
          fontWeight: FontWeight.w600,
          height: 1.1,
          color: GlowColors.ink,
        ),
        headlineMedium: display.copyWith(
          fontSize: 26,
          fontWeight: FontWeight.w600,
          color: GlowColors.ink,
        ),
        headlineSmall: display.copyWith(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: GlowColors.ink,
        ),
        titleLarge: body.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: GlowColors.ink,
        ),
        titleMedium: body.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: GlowColors.ink,
        ),
        bodyLarge: body.copyWith(
          fontSize: 16,
          height: 1.4,
          color: GlowColors.brown,
        ),
        bodyMedium: body.copyWith(
          fontSize: 14.5,
          height: 1.4,
          color: GlowColors.brown,
        ),
        bodySmall: body.copyWith(
          fontSize: 12.5,
          height: 1.35,
          color: GlowColors.muted,
        ),
        labelLarge: body.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: GlowColors.ink,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: GlowColors.cream,
        foregroundColor: GlowColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: display.copyWith(fontSize: 22, color: GlowColors.ink),
      ),
      iconTheme: const IconThemeData(color: GlowColors.brown),
      dividerColor: GlowColors.line,
      snackBarTheme: SnackBarThemeData(
        backgroundColor: GlowColors.ink,
        contentTextStyle: body.copyWith(color: GlowColors.ivory),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
