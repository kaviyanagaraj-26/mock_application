import 'package:flutter/material.dart';

class IndianColors {
  IndianColors._();

  static const Color sindoor = Color(0xFF8B1E1E);
  static const Color deepMaroon = Color(0xFF5B1313);
  static const Color vermilion = Color(0xFFC63D2F);
  static const Color saffron = Color(0xFFEF8E2E);
  static const Color turmeric = Color(0xFFE5A829);
  static const Color gold = Color(0xFFD4A63A);
  static const Color lightGold = Color(0xFFF3D99B);
  static const Color peacockTeal = Color(0xFF0E6668);
  static const Color peacockBlue = Color(0xFF173F5F);
  static const Color mehendi = Color(0xFF4D6B3C);
  static const Color kumkum = Color(0xFFB83A4B);
  static const Color sandalwood = Color(0xFFFBF4E6);
  static const Color ivory = Color(0xFFFFFCF5);
  static const Color parchment = Color(0xFFFDF3D7);
  static const Color tanjoreInk = Color(0xFF3B1D12);
  static const Color cocoa = Color(0xFF6B4332);

  static const List<Color> maroonGradient = [Color(0xFF5B1313), Color(0xFF8B1E1E), Color(0xFFC05321)];
  static const List<Color> tanjoreGold = [Color(0xFFB8831D), Color(0xFFF3D99B), Color(0xFFD4A63A), Color(0xFF9E6B14)];
}

class IndianTypography {
  IndianTypography._();

  static const List<String> serifFallback = ['Palatino Linotype', 'Book Antiqua', 'Nirmala UI', 'serif'];

  static TextStyle serif({
    double size = 20,
    FontWeight weight = FontWeight.w700,
    Color color = IndianColors.tanjoreInk,
    double letterSpacing = 0.3,
    double height = 1.2,
  }) {
    return TextStyle(
      fontFamily: 'Georgia',
      fontFamilyFallback: serifFallback,
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }
}

ThemeData buildIndianTheme({required bool dark}) {
  final scheme = ColorScheme.fromSeed(
    seedColor: IndianColors.sindoor,
    brightness: dark ? Brightness.dark : Brightness.light,
    primary: dark ? const Color(0xFFF0A65A) : IndianColors.sindoor,
    secondary: dark ? IndianColors.turmeric : IndianColors.saffron,
    tertiary: IndianColors.peacockTeal,
    surface: dark ? const Color(0xFF2A1D17) : IndianColors.ivory,
  );
  final base = ThemeData.from(colorScheme: scheme, useMaterial3: true);
  final textColor = dark ? const Color(0xFFF7EBD9) : IndianColors.tanjoreInk;

  return base.copyWith(
    scaffoldBackgroundColor: dark ? const Color(0xFF19110E) : IndianColors.sandalwood,
    textTheme: base.textTheme.apply(
      fontFamily: 'Segoe UI',
      fontFamilyFallback: const ['Nirmala UI', 'Roboto', 'sans-serif'],
      bodyColor: textColor,
      displayColor: textColor,
    ).copyWith(
      displayLarge: IndianTypography.serif(size: 32, color: textColor),
      displayMedium: IndianTypography.serif(size: 28, color: textColor),
      headlineLarge: IndianTypography.serif(size: 26, color: textColor),
      headlineMedium: IndianTypography.serif(size: 24, color: textColor),
      headlineSmall: IndianTypography.serif(size: 21, color: textColor),
      titleLarge: IndianTypography.serif(size: 19, color: textColor),
    ),
    appBarTheme: AppBarThemeData(
      backgroundColor: IndianColors.deepMaroon,
      foregroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: IndianTypography.serif(size: 20, color: Colors.white, weight: FontWeight.w800, letterSpacing: 1.4),
    ),
    cardTheme: CardThemeData(
      elevation: 1.5,
      color: dark ? const Color(0xFF2A1D17) : IndianColors.ivory,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: IndianColors.gold.withValues(alpha: dark ? 0.32 : 0.28)),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: dark ? const Color(0xFF34251D) : const Color(0xFFFFFDF7),
      selectedColor: IndianColors.sindoor,
      side: BorderSide(color: IndianColors.gold.withValues(alpha: 0.35)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      labelStyle: TextStyle(color: textColor, fontWeight: FontWeight.w600),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: dark ? const Color(0xFF241913) : const Color(0xFFFFF9EF),
      indicatorColor: IndianColors.saffron.withValues(alpha: 0.24),
      elevation: 6,
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: dark ? const Color(0xFF241913) : const Color(0xFFFFF9EF),
      indicatorColor: IndianColors.saffron.withValues(alpha: 0.24),
      selectedIconTheme: const IconThemeData(color: IndianColors.sindoor),
      selectedLabelTextStyle: const TextStyle(color: IndianColors.sindoor, fontWeight: FontWeight.w700),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: dark ? IndianColors.saffron : IndianColors.sindoor,
        foregroundColor: dark ? const Color(0xFF24130B) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: dark ? const Color(0xFF2A1D17) : IndianColors.ivory,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: IndianColors.gold.withValues(alpha: 0.5)),
      ),
    ),
  );
}
