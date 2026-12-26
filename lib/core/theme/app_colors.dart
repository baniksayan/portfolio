import 'package:flutter/material.dart';

/// Hybrid Premium color palette combining a deep obsidian hero and closing band
/// with crisp pure-white / soft off-white editorial content sections.
abstract final class AppColors {
  // Dark surfaces (hero, project detail header, contact band)
  static const Color darkBg = Color(0xFF07090F);
  static const Color darkSurface = Color(0xFF0D1321);
  static const Color darkSurfaceElevated = Color(0xFF131B2E);
  static const Color darkCard = Color(0xFF111827);
  static const Color darkBorder = Color(0xFF1E293B);
  static const Color darkBorderSubtle = Color(0x1AFFFFFF);

  // Dark text tokens
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFFCBD5E1);
  static const Color darkTextMuted = Color(0xFF94A3B8);

  // Light surfaces (primary content sections)
  static const Color lightBg = Color(0xFFFFFFFF);
  static const Color lightBgAlt = Color(0xFFF7F8FB);
  static const Color lightBgMuted = Color(0xFFF1F5F9);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightBorderStrong = Color(0xFFCBD5E1);

  // Light text tokens
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);
  static const Color lightTextMuted = Color(0xFF64748B);

  // Restrained accents
  static const Color electricBlue = Color(0xFF2563EB);
  static const Color electricBlueLight = Color(0xFF60A5FA);
  static const Color indigo = Color(0xFF4F46E5);
  static const Color violet = Color(0xFF6D28D9);
  static const Color teal = Color(0xFF0D9488);
  static const Color emerald = Color(0xFF059669);
  static const Color amber = Color(0xFFD97706);

  // Status pills
  static const Color statusOngoingBg = Color(0xFFECFDF5);
  static const Color statusOngoingText = Color(0xFF047857);
  static const Color statusOngoingBorder = Color(0xFFA7F3D0);

  static const Color statusWipBg = Color(0xFFFFFBEB);
  static const Color statusWipText = Color(0xFFB45309);
  static const Color statusWipBorder = Color(0xFFFDE68A);

  static const Color statusCompletedBg = Color(0xFFEFF6FF);
  static const Color statusCompletedText = Color(0xFF1D4ED8);
  static const Color statusCompletedBorder = Color(0xFFBFDBFE);

  static const Color statusArchivedBg = Color(0xFFF1F5F9);
  static const Color statusArchivedText = Color(0xFF475569);
  static const Color statusArchivedBorder = Color(0xFFCBD5E1);

  // Signature restrained gradient
  static const LinearGradient accentGradient = LinearGradient(
    colors: [electricBlue, indigo],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradientSubtle = LinearGradient(
    colors: [Color(0xFF3B82F6), Color(0xFF6366F1), Color(0xFF7C3AED)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient darkHeroGradient = LinearGradient(
    colors: [Color(0xFF07090F), Color(0xFF0B1120), Color(0xFF0F172A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
