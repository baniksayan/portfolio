/// Shared spacing, radius, and motion tokens for consistent rhythm.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
  static const double xxxl = 64;
  static const double sectionDesktop = 104;
  static const double sectionTablet = 92;
  static const double sectionMobile = 84;

  static const double navBarHeight = 72;

  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 18;
  static const double radiusXl = 24;
  static const double radiusPill = 999;

  static double sectionVertical(double width) {
    if (width >= 1024) return sectionDesktop;
    if (width >= 600) return sectionTablet;
    return sectionMobile;
  }
}

/// Shared motion curves and durations.
abstract final class AppDurations {
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration normal = Duration(milliseconds: 280);
  static const Duration slow = Duration(milliseconds: 480);
  static const Duration reveal = Duration(milliseconds: 560);
  static const Duration roleCycle = Duration(milliseconds: 2800);
}
