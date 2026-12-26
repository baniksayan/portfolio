/// Computes human-readable professional experience duration dynamically
/// from a verified start date (e.g. June 2025 – Present).
abstract final class ExperienceCalculator {
  /// Returns total completed months between [startDate] and [asOf] (defaults to now).
  static int completedMonths(DateTime startDate, {DateTime? asOf}) {
    final DateTime now = asOf ?? DateTime.now();
    if (now.isBefore(startDate)) return 0;

    int months = (now.year - startDate.year) * 12 + (now.month - startDate.month);
    if (now.day < startDate.day) {
      months -= 1;
    }
    return months < 0 ? 0 : months;
  }

  /// Formats experience cleanly, e.g. `"1.5+ years"` or `"1 year"` or `"8 months"`.
  static String formatShort(DateTime startDate, {DateTime? asOf}) {
    final int months = completedMonths(startDate, asOf: asOf);
    if (months < 12) {
      return months == 1 ? '1 month' : '$months months';
    }
    final int years = months ~/ 12;
    final int remainder = months % 12;
    if (remainder >= 6) {
      return '$years.5+ yrs';
    }
    return years == 1 ? '1+ yr' : '$years+ yrs';
  }

  /// Formats a detailed phrase, e.g. `"1.5+ years"` (for prose/badges).
  static String formatLabel(DateTime startDate, {DateTime? asOf}) {
    final int months = completedMonths(startDate, asOf: asOf);
    if (months < 12) {
      return months == 1 ? '1 month' : '$months months';
    }
    final int years = months ~/ 12;
    final int remainder = months % 12;
    if (remainder >= 6) {
      return '$years.5+ years';
    }
    return years == 1 ? '1+ year' : '$years+ years';
  }

  /// Exact breakdown string, e.g. `"1 yr 6 mos"`.
  static String formatExact(DateTime startDate, {DateTime? asOf}) {
    final int months = completedMonths(startDate, asOf: asOf);
    final int years = months ~/ 12;
    final int remainder = months % 12;
    if (years == 0) {
      return remainder == 1 ? '1 mo' : '$remainder mos';
    }
    final String y = years == 1 ? '1 yr' : '$years yrs';
    if (remainder == 0) return y;
    final String m = remainder == 1 ? '1 mo' : '$remainder mos';
    return '$y $m';
  }
}
