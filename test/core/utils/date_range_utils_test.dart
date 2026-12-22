import 'package:flutter_test/flutter_test.dart';
import 'package:weider/core/utils/date_range_utils.dart';

void main() {
  group('DateRangeUtils.overlapDays', () {
    test('returns 0 when ranges do not overlap', () {
      final days = DateRangeUtils.overlapDays(
        start1: DateTime(2026, 1, 1),
        end1: DateTime(2026, 1, 10),
        start2: DateTime(2026, 1, 11),
        end2: DateTime(2026, 1, 20),
      );
      expect(days, 0);
    });

    test('returns 1 for single-day boundary touch when inclusive', () {
      final days = DateRangeUtils.overlapDays(
        start1: DateTime(2026, 1, 1),
        end1: DateTime(2026, 1, 10),
        start2: DateTime(2026, 1, 10),
        end2: DateTime(2026, 1, 20),
      );
      expect(days, 1);
    });

    test('returns 0 for single-day boundary touch when exclusive', () {
      final days = DateRangeUtils.overlapDays(
        start1: DateTime(2026, 1, 1),
        end1: DateTime(2026, 1, 10),
        start2: DateTime(2026, 1, 10),
        end2: DateTime(2026, 1, 20),
        inclusive: false,
      );
      expect(days, 0);
    });

    test('ignores time-of-day differences within dates', () {
      final days = DateRangeUtils.overlapDays(
        start1: DateTime(2026, 5, 1, 23, 59),
        end1: DateTime(2026, 5, 5, 0, 1),
        start2: DateTime(2026, 5, 1, 0, 0),
        end2: DateTime(2026, 5, 31, 23, 59),
      );
      expect(days, 5);
    });

    test('computes full month containment accurately', () {
      final days = DateRangeUtils.overlapDays(
        start1: DateTime(2026, 1, 15),
        end1: DateTime(2026, 4, 15),
        start2: DateTime(2026, 2, 1),
        end2: DateTime(2026, 2, 28),
      );
      expect(days, 28);
    });
  });
}
