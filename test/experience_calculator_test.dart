import 'package:flutter_test/flutter_test.dart';
import 'package:sayan_banik_portfolio/core/utils/experience_calculator.dart';

void main() {
  group('ExperienceCalculator', () {
    final DateTime start = DateTime(2025, 6, 1);

    test('computes 18 months / 1.5+ years as of December 2026', () {
      final DateTime dec2026 = DateTime(2026, 12, 26);
      expect(ExperienceCalculator.completedMonths(start, asOf: dec2026), 18);
      expect(ExperienceCalculator.formatLabel(start, asOf: dec2026), '1.5+ years');
      expect(ExperienceCalculator.formatShort(start, asOf: dec2026), '1.5+ yrs');
      expect(ExperienceCalculator.formatExact(start, asOf: dec2026), '1 yr 6 mos');
    });

    test('formats sub-year duration cleanly', () {
      expect(
        ExperienceCalculator.formatLabel(start, asOf: DateTime(2025, 11, 15)),
        '5 months',
      );
      expect(
        ExperienceCalculator.formatLabel(start, asOf: DateTime(2025, 7, 10)),
        '1 month',
      );
    });

    test('returns 0 months when asOf is before start date', () {
      expect(
        ExperienceCalculator.completedMonths(start, asOf: DateTime(2025, 1, 1)),
        0,
      );
    });
  });
}
