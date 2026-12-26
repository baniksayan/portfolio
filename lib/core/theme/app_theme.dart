import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import 'app_colors.dart';
import 'app_typography.dart';

/// Material 3 theme tailored for the Hybrid Premium portfolio design.
abstract final class AppTheme {
  static ThemeData light() {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: AppColors.electricBlue,
      brightness: Brightness.light,
      primary: AppColors.electricBlue,
      secondary: AppColors.indigo,
      surface: AppColors.lightBg,
      onSurface: AppColors.lightTextPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      fontFamily: AppTypography.bodyFamily,
      scaffoldBackgroundColor: AppColors.lightBg,
      textTheme: AppTypography.buildTextTheme().apply(
        bodyColor: AppColors.lightTextSecondary,
        displayColor: AppColors.lightTextPrimary,
      ),
      dividerColor: AppColors.lightBorder,
      tooltipTheme: TooltipThemeData(
        waitDuration: const Duration(milliseconds: 350),
        decoration: BoxDecoration(
          color: AppColors.darkSurfaceElevated,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          border: Border.all(color: AppColors.darkBorder),
        ),
        textStyle: AppTypography.bodySmall(dark: true).copyWith(fontSize: 12),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.all(AppColors.lightBorderStrong),
        radius: const Radius.circular(AppSpacing.radiusPill),
        thickness: WidgetStateProperty.all(6),
      ),
      focusColor: AppColors.electricBlue.withValues(alpha: 0.16),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.lightBg,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        ),
      ),
    );
  }
}
