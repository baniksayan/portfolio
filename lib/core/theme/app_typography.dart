import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Typography scale built on locally bundled Plus Jakarta Sans (headings),
/// Inter (body/UI), and JetBrains Mono (technical labels & identifiers).
abstract final class AppTypography {
  static const String displayFamily = 'PlusJakartaSans';
  static const String bodyFamily = 'Inter';
  static const String monoFamily = 'JetBrainsMono';

  static TextStyle heroDisplay(double viewportWidth) {
    final double size = viewportWidth >= 1200
        ? 60
        : viewportWidth >= 900
            ? 48
            : viewportWidth >= 600
                ? 40
                : 33;
    return TextStyle(
      fontFamily: displayFamily,
      fontSize: size,
      fontWeight: FontWeight.w800,
      height: 1.08,
      letterSpacing: -size * 0.032,
      color: AppColors.darkTextPrimary,
    );
  }

  static TextStyle pageTitle(double viewportWidth, {bool dark = true}) {
    final double size = viewportWidth >= 900 ? 44 : viewportWidth >= 600 ? 36 : 30;
    return TextStyle(
      fontFamily: displayFamily,
      fontSize: size,
      fontWeight: FontWeight.w800,
      height: 1.12,
      letterSpacing: -size * 0.028,
      color: dark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
    );
  }

  static TextStyle sectionTitle(double viewportWidth, {bool dark = false}) {
    final double size = viewportWidth >= 900 ? 38 : viewportWidth >= 600 ? 32 : 27;
    return TextStyle(
      fontFamily: displayFamily,
      fontSize: size,
      fontWeight: FontWeight.w700,
      height: 1.16,
      letterSpacing: -size * 0.025,
      color: dark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
    );
  }

  static TextStyle cardTitle({bool dark = false, double size = 20}) {
    return TextStyle(
      fontFamily: displayFamily,
      fontSize: size,
      fontWeight: FontWeight.w700,
      height: 1.25,
      letterSpacing: -0.35,
      color: dark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
    );
  }

  static TextStyle bodyLarge({bool dark = false}) {
    return TextStyle(
      fontFamily: bodyFamily,
      fontSize: 17,
      fontWeight: FontWeight.w400,
      height: 1.65,
      color: dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
    );
  }

  static TextStyle body({bool dark = false, double size = 15}) {
    return TextStyle(
      fontFamily: bodyFamily,
      fontSize: size,
      fontWeight: FontWeight.w400,
      height: 1.62,
      color: dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
    );
  }

  static TextStyle bodySmall({bool dark = false}) {
    return TextStyle(
      fontFamily: bodyFamily,
      fontSize: 13.5,
      fontWeight: FontWeight.w400,
      height: 1.5,
      color: dark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
    );
  }

  static TextStyle label({bool dark = false, Color? color}) {
    return TextStyle(
      fontFamily: bodyFamily,
      fontSize: 13.5,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.05,
      color: color ??
          (dark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
    );
  }

  static TextStyle monoLabel({bool dark = false, Color? color, double size = 11.5}) {
    return TextStyle(
      fontFamily: monoFamily,
      fontSize: size,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.85,
      color: color ?? (dark ? AppColors.electricBlueLight : AppColors.electricBlue),
    );
  }

  static TextTheme buildTextTheme() {
    return const TextTheme(
      displayLarge: TextStyle(fontFamily: displayFamily, fontWeight: FontWeight.w800),
      displayMedium: TextStyle(fontFamily: displayFamily, fontWeight: FontWeight.w700),
      headlineLarge: TextStyle(fontFamily: displayFamily, fontWeight: FontWeight.w700),
      headlineMedium: TextStyle(fontFamily: displayFamily, fontWeight: FontWeight.w700),
      titleLarge: TextStyle(fontFamily: displayFamily, fontWeight: FontWeight.w700),
      titleMedium: TextStyle(fontFamily: bodyFamily, fontWeight: FontWeight.w600),
      bodyLarge: TextStyle(fontFamily: bodyFamily, fontWeight: FontWeight.w400),
      bodyMedium: TextStyle(fontFamily: bodyFamily, fontWeight: FontWeight.w400),
      bodySmall: TextStyle(fontFamily: bodyFamily, fontWeight: FontWeight.w400),
      labelLarge: TextStyle(fontFamily: bodyFamily, fontWeight: FontWeight.w600),
      labelMedium: TextStyle(fontFamily: monoFamily, fontWeight: FontWeight.w500),
      labelSmall: TextStyle(fontFamily: monoFamily, fontWeight: FontWeight.w500),
    );
  }
}
