import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Backgrounds
  static const Color background = Color(0xFF1A1A1E);
  static const Color cardBg = Color(0xE01E1E23); // near-opaque dark glass

  // Borders / Glass
  static const Color glassBorder = Color(0x26FFFFFF); // rgba(255,255,255,0.15)
  static const Color glassWhite = Color(0x14FFFFFF);

  // Input
  static const Color inputFill = Color(0x14FFFFFF); // rgba(255,255,255,0.08)
  static const Color inputIconColor = Color(0xFF6E6E73);

  // Accent
  static const Color accentTeal = Color(0xFF009FAF);
  static const Color accentTealLight = Color(0xFF00C2D4);
  static const Color accentBlue = Color(0xFF0078FF);

  // Text
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFFAEAEB2);
  static const Color textHint = Color(0xFF6E6E73);

  // Button
  static const Color buttonDark = Color(0xFF0A1628);
}

class AppTextStyles {
  static TextStyle brandTitle(double size) => GoogleFonts.orbitron(
        fontSize: size,
        fontWeight: FontWeight.w900,
        color: AppColors.textPrimary,
        letterSpacing: 3.0,
      );

  static TextStyle headingLarge = GoogleFonts.orbitron(
    fontSize: 26,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    letterSpacing: 1.0,
    height: 1.25,
  );

  static TextStyle body = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );

  static TextStyle bodySecondary = GoogleFonts.inter(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  static TextStyle buttonLabel = GoogleFonts.inter(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: 1.8,
  );

  static TextStyle link = GoogleFonts.inter(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AppColors.accentTeal,
  );

  static TextStyle caption = GoogleFonts.inter(
    fontSize: 11,
    fontWeight: FontWeight.w400,
    color: AppColors.textHint,
  );
}

ThemeData buildAppTheme() {
  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.accentTeal,
      secondary: AppColors.accentBlue,
      surface: AppColors.background,
    ),
    textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
    useMaterial3: true,
  );
}
