import 'package:flutter_test/flutter_test.dart';
import 'package:weider/core/constants/intervals/intervals.dart';
import 'package:weider/core/utils/end_date_calc.dart';

void main() {
  group('calcSubscriptonEndDate', () {
    test('adds 1 month for standard mid-month date', () {
      final start = DateTime(2026, 3, 15);
      expect(
        calcSubscriptonEndDate(start, Intervals.month),
        DateTime(2026, 4, 15),
      );
    });

    test('clamps Jan 31 + 1 month to Feb 28 in non-leap year', () {
      final start = DateTime(2025, 1, 31);
      expect(
        calcSubscriptonEndDate(start, Intervals.month),
        DateTime(2025, 2, 28),
      );
    });

    test('clamps Jan 31 + 1 month to Feb 29 in leap year', () {
      final start = DateTime(2024, 1, 31);
      expect(
        calcSubscriptonEndDate(start, Intervals.month),
        DateTime(2024, 2, 29),
      );
    });

    test('clamps Mar 31 + 1 month to Apr 30', () {
      final start = DateTime(2026, 3, 31);
      expect(
        calcSubscriptonEndDate(start, Intervals.month),
        DateTime(2026, 4, 30),
      );
    });

    test('handles year rollover for 3 months and 6 months', () {
      final nov = DateTime(2026, 11, 30);
      expect(
        calcSubscriptonEndDate(nov, Intervals.threeMonth),
        DateTime(2027, 2, 28),
      );
      expect(
        calcSubscriptonEndDate(DateTime(2026, 8, 31), Intervals.sixMonth),
        DateTime(2027, 2, 28),
      );
    });

    test('handles 12-month interval including leap day start', () {
      expect(
        calcSubscriptonEndDate(DateTime(2024, 2, 29), Intervals.year),
        DateTime(2025, 2, 28),
      );
      expect(
        calcSubscriptonEndDate(DateTime(2023, 2, 28), Intervals.year),
        DateTime(2024, 2, 28),
      );
    });
  });
}
