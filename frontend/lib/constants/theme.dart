import 'package:flutter/material.dart';

class AgriPageTransitionsBuilder extends PageTransitionsBuilder {
  const AgriPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curvedAnimation = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curvedAnimation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.035),
          end: Offset.zero,
        ).animate(curvedAnimation),
        child: child,
      ),
    );
  }
}

class AppTheme {
  // Premium Agricultural Color Palette
  static const Color forestGreen = Color(0xFF176B45); // Primary forest green
  static const Color deepGreen = Color(0xFF105B38); // Deep green
  static const Color freshLeafGreen = Color(0xFF64B96A); // Fresh leaf green
  static const Color soilGold = Color(0xFFD9A441); // Soil gold
  static const Color tealAccent = Color(0xFF008577); // Teal
  static const Color backgroundLight = Color(0xFFF7FAF6); // Background
  static const Color cardWhite = Color(0xFFFFFFFF); // Card background
  static const Color primaryText = Color(0xFF183A27); // Primary text
  static const Color secondaryText = Color(0xFF66756B); // Secondary text
  static const Color cardBorder = Color(0xFFE4ECE6); // Subtle border

  // Agricultural Color Palette (backward compatible aliases)
  static const Color primaryGreen = forestGreen; // Deep Forest Green
  static const Color primaryDarkGreen = deepGreen; // Dark Canopy Green
  static const Color secondaryGreen = freshLeafGreen; // Emerald Green
  static const Color accentLeaf = Color(0xFF4CAF50); // Vibrant Leaf Green
  static const Color accentLight = Color(0xFFE8F5EE); // Soft Mint Surface
  static const Color accentSalinity = Color(
    0xFFE65100,
  ); // Salinity Amber Warning
  static const Color alertRed = Color(0xFFC62828); // Pathogen / Alert Red
  static const Color neutralDark = Color(0xFF212121);
  static const Color neutralLight = backgroundLight;

  static const Color darkBackground = Color(0xFF0B1411);
  static const Color darkSurface = Color(0xFF14231D);
  static const Color darkAccent = Color(0xFF69C58C);
  static const Color darkElevatedSurface = Color(0xFF1B2C23);
  static const Color darkTintSurface = Color(0xFF20382B);
  static const Color darkBorder = Color(0xFF294537);
  static const Color darkPrimaryText = Color(0xFFE7F1EA);
  static const Color darkSecondaryText = Color(0xFFB0C4B7);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color surfaceCard(BuildContext context) =>
      isDark(context) ? darkSurface : cardWhite;

  static Color surfaceElevated(BuildContext context) =>
      isDark(context) ? darkElevatedSurface : const Color(0xFFF4F7F4);

  static Color surfaceTint(BuildContext context) =>
      isDark(context) ? darkTintSurface : const Color(0xFFEAF3EC);

  static Color borderColor(BuildContext context) =>
      isDark(context) ? darkBorder : cardBorder;

  static Color textPrimary(BuildContext context) =>
      isDark(context) ? darkPrimaryText : primaryText;

  static Color textSecondary(BuildContext context) =>
      isDark(context) ? darkSecondaryText : secondaryText;

  static Color accentOnSurface(BuildContext context) =>
      isDark(context) ? darkAccent : forestGreen;

  // Light Theme
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      splashFactory: InkRipple.splashFactory,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: AgriPageTransitionsBuilder(),
          TargetPlatform.iOS: AgriPageTransitionsBuilder(),
          TargetPlatform.fuchsia: AgriPageTransitionsBuilder(),
          TargetPlatform.linux: AgriPageTransitionsBuilder(),
          TargetPlatform.macOS: AgriPageTransitionsBuilder(),
          TargetPlatform.windows: AgriPageTransitionsBuilder(),
        },
      ),
      colorScheme: ColorScheme.fromSeed(
        seedColor: forestGreen,
        primary: forestGreen,
        secondary: freshLeafGreen,
        tertiary: tealAccent,
        surface: cardWhite,
        error: alertRed,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: backgroundLight,
      appBarTheme: const AppBarTheme(
        backgroundColor: forestGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          letterSpacing: 0.3,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shadowColor: forestGreen.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: cardBorder, width: 1),
        ),
        color: cardWhite,
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: forestGreen,
          foregroundColor: Colors.white,
          elevation: 2,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: forestGreen,
          side: const BorderSide(color: forestGreen, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: forestGreen, width: 1.8),
        ),
        labelStyle: const TextStyle(color: primaryText),
      ),
    );
  }

  // Dark Theme
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      splashFactory: InkRipple.splashFactory,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: AgriPageTransitionsBuilder(),
          TargetPlatform.iOS: AgriPageTransitionsBuilder(),
          TargetPlatform.fuchsia: AgriPageTransitionsBuilder(),
          TargetPlatform.linux: AgriPageTransitionsBuilder(),
          TargetPlatform.macOS: AgriPageTransitionsBuilder(),
          TargetPlatform.windows: AgriPageTransitionsBuilder(),
        },
      ),
      colorScheme: ColorScheme.fromSeed(
        seedColor: darkAccent,
        primary: darkAccent,
        secondary: const Color(0xFF9AD9AE),
        surface: darkSurface,
        error: const Color(0xFFEF5350),
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: darkBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: darkSurface,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: darkBorder, width: 1),
        ),
        color: darkSurface,
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: darkAccent,
          foregroundColor: darkBackground,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: darkAccent, width: 1.8),
        ),
        labelStyle: const TextStyle(color: darkSecondaryText),
      ),
    );
  }
}
