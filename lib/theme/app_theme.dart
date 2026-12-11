import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Twitter / X Premium Design System & Theme Definitions
class AppTheme {
  // Brand Colors (Twitter Blue & Red)
  static const Color twitterBlue = Color(0xFF1D9BF0);
  static const Color twitterRed = Color(0xFFF4212E);
  static const Color twitterGreen = Color(0xFF00BA72);
  static const Color twitterGold = Color(0xFFFFD700);

  // Twitter Light Theme Palette
  static const Color lightBackground = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFF7F9FA);
  static const Color lightForeground = Color(0xFF0F1419);
  static const Color lightMuted = Color(0xFFEFF3F4);
  static const Color lightMutedForeground = Color(0xFF536471);
  static const Color lightBorder = Color(0xFFCFD9DE);
  static const Color lightAccent = Color(0xFFE8F5FD);

  // Twitter Dark Theme Palette (Lights Out - True OLED Black)
  static const Color darkBackground = Color(0xFF000000);
  static const Color darkCard = Color(0xFF16181C);
  static const Color darkForeground = Color(0xFFE7E9EA);
  static const Color darkMuted = Color(0xFF202327);
  static const Color darkMutedForeground = Color(0xFF71767B);
  static const Color darkBorder = Color(0xFF2F3336);
  static const Color darkAccent = Color(0xFF0C202D);

  static const double borderRadiusValue = 20.0;

  static ThemeData get lightTheme {
    final textTheme = GoogleFonts.openSansTextTheme(ThemeData.light().textTheme);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: lightBackground,
      primaryColor: twitterBlue,
      colorScheme: const ColorScheme.light(
        primary: twitterBlue,
        onPrimary: Colors.white,
        secondary: lightForeground,
        onSecondary: Colors.white,
        surface: lightCard,
        onSurface: lightForeground,
        error: twitterRed,
        onError: Colors.white,
        outline: lightBorder,
      ),
      textTheme: textTheme.copyWith(
        titleLarge: textTheme.titleLarge?.copyWith(
          color: lightForeground,
          fontWeight: FontWeight.w800,
        ),
        titleMedium: textTheme.titleMedium?.copyWith(
          color: lightMutedForeground,
          fontWeight: FontWeight.w600,
        ),
        bodyMedium: textTheme.bodyMedium?.copyWith(
          color: lightForeground,
        ),
        bodySmall: textTheme.bodySmall?.copyWith(
          color: lightMutedForeground,
        ),
      ),
      cardTheme: CardThemeData(
        color: lightCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadiusValue),
          side: const BorderSide(color: lightBorder, width: 1),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: lightBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.openSans(
          color: lightForeground,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
        iconTheme: const IconThemeData(color: lightForeground),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: lightMuted,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(color: Colors.transparent, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(color: twitterBlue, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        hintStyle: const TextStyle(color: lightMutedForeground),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: twitterBlue,
        foregroundColor: Colors.white,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: twitterBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: lightBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadiusValue),
          side: const BorderSide(color: lightBorder, width: 1),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: lightBackground,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }

  static ThemeData get darkTheme {
    final textTheme = GoogleFonts.openSansTextTheme(ThemeData.dark().textTheme);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBackground,
      primaryColor: twitterBlue,
      colorScheme: const ColorScheme.dark(
        primary: twitterBlue,
        onPrimary: Colors.white,
        secondary: darkForeground,
        onSecondary: Colors.black,
        surface: darkCard,
        onSurface: darkForeground,
        error: twitterRed,
        onError: Colors.white,
        outline: darkBorder,
      ),
      textTheme: textTheme.copyWith(
        titleLarge: textTheme.titleLarge?.copyWith(
          color: darkForeground,
          fontWeight: FontWeight.w800,
        ),
        titleMedium: textTheme.titleMedium?.copyWith(
          color: darkMutedForeground,
          fontWeight: FontWeight.w600,
        ),
        bodyMedium: textTheme.bodyMedium?.copyWith(
          color: darkForeground,
        ),
        bodySmall: textTheme.bodySmall?.copyWith(
          color: darkMutedForeground,
        ),
      ),
      cardTheme: CardThemeData(
        color: darkCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadiusValue),
          side: const BorderSide(color: darkBorder, width: 1),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: darkBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.openSans(
          color: darkForeground,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
        iconTheme: const IconThemeData(color: darkForeground),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkMuted,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(color: Colors.transparent, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(color: twitterBlue, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        hintStyle: const TextStyle(color: darkMutedForeground),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: twitterBlue,
        foregroundColor: Colors.white,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: twitterBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: darkCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadiusValue),
          side: const BorderSide(color: darkBorder, width: 1),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: darkCard,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }
}
