import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Light Mode (Neo-Brutalism Warm Ivory)
  static const Color warmIvory = Color(0xFFF8F6F0);
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color midnightNavy = Color(0xFF0F203E);
  static const Color champagneGold = Color(0xFFD4AF37);
  static const Color softGold = Color(0xFFF7EED2);
  static const Color inkDark = Color(0xFF101828);
  static const Color slateMuted = Color(0xFF475467);

  // Dark Mode (Cyber Midnight)
  static const Color cyberMidnight = Color(0xFF0B132B);
  static const Color cyberCard = Color(0xFF152243);
  static const Color cyberBorder = Color(0xFF3A506B);

  // Semantic Accents
  static const Color emeraldPass = Color(0xFF15803D);
  static const Color crimsonFail = Color(0xFFB91C1C);
  static const Color cobaltTag = Color(0xFF1D4ED8);
  static const Color amberTag = Color(0xFFB45309);
  static const Color purpleTag = Color(0xFF6D28D9);
}

class AppTheme {
  static TextStyle jakarta({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    try {
      return GoogleFonts.plusJakartaSans(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );
    } catch (_) {
      return TextStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );
    }
  }

  static TextStyle mono({
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
    double? height,
  }) {
    try {
      return GoogleFonts.jetBrainsMono(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
      );
    } catch (_) {
      return TextStyle(
        fontFamily: 'monospace',
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
      );
    }
  }

  static ThemeData buildTheme({required bool isDark, required bool isEasyMode}) {
    final bg = isDark ? AppColors.cyberMidnight : AppColors.warmIvory;
    final surface = isDark ? AppColors.cyberCard : AppColors.cardWhite;
    final onSurface = isDark ? Colors.white : AppColors.inkDark;
    final borderColor = isDark ? AppColors.champagneGold : AppColors.midnightNavy;

    final baseText = ThemeData(
      brightness: isDark ? Brightness.dark : Brightness.light,
      useMaterial3: true,
    ).textTheme;

    TextTheme textTheme;
    try {
      textTheme = GoogleFonts.plusJakartaSansTextTheme(baseText).apply(
        bodyColor: onSurface,
        displayColor: onSurface,
      );
    } catch (_) {
      textTheme = baseText.apply(bodyColor: onSurface, displayColor: onSurface);
    }

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: bg,
      primaryColor: AppColors.midnightNavy,
      colorScheme: ColorScheme(
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: AppColors.midnightNavy,
        onPrimary: Colors.white,
        secondary: AppColors.champagneGold,
        onSecondary: AppColors.midnightNavy,
        error: AppColors.crimsonFail,
        onError: Colors.white,
        surface: surface,
        onSurface: onSurface,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: onSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: jakarta(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: onSurface,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: isEasyMode ? 18 : 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor, width: 1.4),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor, width: 1.4),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.champagneGold, width: 2.2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: Size(88, isEasyMode ? 56 : 48),
          backgroundColor: AppColors.champagneGold,
          foregroundColor: AppColors.midnightNavy,
          elevation: 0,
          textStyle: jakarta(fontSize: 15, fontWeight: FontWeight.w800),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppColors.midnightNavy, width: 1.4),
          ),
        ),
      ),
    );
  }
}
