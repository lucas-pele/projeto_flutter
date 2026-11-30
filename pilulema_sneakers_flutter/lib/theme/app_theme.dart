import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Tokens de design extraídos do Figma "Pilulema Sneakers - OG".
class AppColors {
  AppColors._();

  static const bg = Color(0xFF0A0A0C);
  static const surface = Color(0xFF141418);
  static const surface2 = Color(0xFF1D1D24);
  static const border = Color(0xFF24242C);
  static const primary = Color(0xFF795A91);
  static const primarySoft = Color(0x1A795A91);
  static const text = Color(0xFFFFFFFF);
  static const muted = Color(0xFF8A8A93);
  static const muted2 = Color(0xFFA8A8B2);
  static const onPrimary = Color(0xFF000000);
  static const imagePlaceholder = Color(0xFF1A1A20);
}

class AppSpace {
  AppSpace._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12.3;
  static const double lg = 16.4;
  static const double xl = 20.5;
  static const double gutter = 24.5;
}

class AppRadius {
  AppRadius._();

  static const double sm = 8.2;
  static const double md = 12.3;
  static const double lg = 16.4;
  static const double xl = 20.5;
  static const double xxl = 24.5;
  static const double pill = 999;
}

/// Tipografia: Outfit (títulos/preços) + Geist (textos).
/// Se a versão do pacote google_fonts não tiver a Geist, usa Inter.
class AppText {
  AppText._();

  static bool? _hasGeist;

  static TextStyle display({
    double size = 14.3,
    FontWeight weight = FontWeight.w700,
    Color color = AppColors.text,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.outfit(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle body({
    double size = 14.3,
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.text,
    double? height,
  }) {
    if (_hasGeist != false) {
      try {
        final style = GoogleFonts.getFont(
          'Geist',
          fontSize: size,
          fontWeight: weight,
          color: color,
          height: height,
        );
        _hasGeist = true;
        return style;
      } catch (_) {
        _hasGeist = false;
      }
    }
    return GoogleFonts.inter(fontSize: size, fontWeight: weight, color: color, height: height);
  }
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      surface: AppColors.bg,
      onSurface: AppColors.text,
      secondary: AppColors.primary,
    ),
    splashFactory: InkRipple.splashFactory,
    highlightColor: Colors.transparent,
  );

  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.text,
      displayColor: AppColors.text,
      fontFamily: AppText.body().fontFamily,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.surface2,
      contentTextStyle: AppText.body(size: 13, weight: FontWeight.w600),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        side: const BorderSide(color: AppColors.border),
      ),
      elevation: 6,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      dragHandleColor: AppColors.border,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
  );
}
