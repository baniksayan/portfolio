/// Responsive layout breakpoints used across the portfolio.
///
/// Layout decisions are always based on available width (`LayoutBuilder` /
/// `MediaQuery.sizeOf(context)`) rather than physical hardware detection.
abstract final class AppBreakpoints {
  /// Compact mobile phones (`< 600 px`).
  static const double mobile = 600;

  /// Tablets and narrow viewports (`600 – 959 px`).
  static const double tablet = 960;

  /// Full desktop navigation threshold (`>= 1180 px`).
  static const double navDesktop = 1180;

  /// Laptops and standard desktops (`>= 1200 px`).
  static const double desktop = 1200;

  /// Wide monitors (`>= 1440 px`).
  static const double wide = 1440;

  /// Maximum readable content width for main sections.
  static const double maxContentWidth = 1240;

  /// Narrower width for reading-heavy prose and case-study copy.
  static const double maxProseWidth = 760;

  /// Returns horizontal page padding appropriate for [width].
  static double horizontalPadding(double width) {
    if (width >= wide) return 48;
    if (width >= tablet) return 36;
    if (width >= mobile) return 24;
    return 18;
  }

  static bool isMobile(double width) => width < mobile;
  static bool isTablet(double width) => width >= mobile && width < desktop;
  static bool isDesktop(double width) => width >= desktop;
}
