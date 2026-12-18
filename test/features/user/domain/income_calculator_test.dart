import 'package:flutter_test/flutter_test.dart';
import 'package:weider/core/constants/intervals/intervals.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/domain/services/income_calculator.dart';

UserModel _makeUser({
  required String id,
  required DateTime startDate,
  required Intervals interval,
  required double price,
}) {
  return UserModel(
    id: id,
    name: 'Member $id',
    startDate: startDate,
    phone: null,
    intervalTime: interval,
    price: price,
    version: 0,
  );
}

void main() {
  group('IncomeCalculator.monthlyIncome', () {
    test('returns 0 for empty user list', () {
      expect(IncomeCalculator.monthlyIncome([], DateTime(2026, 6, 1)), 0.0);
    });

    test('ignores subscriptions completely outside the target month', () {
      final expiredBefore = _makeUser(
        id: '1',
        startDate: DateTime(2026, 1, 1),
        interval: Intervals.month,
        price: 300,
      );
      final startsAfter = _makeUser(
        id: '2',
        startDate: DateTime(2026, 8, 1),
        interval: Intervals.month,
        price: 300,
      );

      expect(
        IncomeCalculator.monthlyIncome([
          expiredBefore,
          startsAfter,
        ], DateTime(2026, 6, 1)),
        0.0,
      );
    });

    test('prorates partial-month subscription by overlapDays * dailyPrice', () {
      // 2026-06-15 -> 2026-07-15 (31 inclusive days total)
      // Overlap with June 2026 (June 15..June 30) = 16 days
      final user = _makeUser(
        id: '1',
        startDate: DateTime(2026, 6, 15),
        interval: Intervals.month,
        price: 310,
      );

      final income = IncomeCalculator.monthlyIncome([
        user,
      ], DateTime(2026, 6, 1));
      expect(income, closeTo(160.0, 0.0001));
    });

    test('sums income across multiple active and partial subscriptions', () {
      // User 1: June 1 -> July 1 (31 days total), 30 days in June -> 310/31 * 30 = 300
      final u1 = _makeUser(
        id: '1',
        startDate: DateTime(2026, 6, 1),
        interval: Intervals.month,
        price: 310,
      );
      // User 2: May 20 -> June 20 (32 days total), 20 days in June -> 320/32 * 20 = 200
      final u2 = _makeUser(
        id: '2',
        startDate: DateTime(2026, 5, 20),
        interval: Intervals.month,
        price: 320,
      );

      final total = IncomeCalculator.monthlyIncome([
        u1,
        u2,
      ], DateTime(2026, 6, 1));
      expect(total, closeTo(500.0, 0.0001));
    });

    test('computes finite dailyPrice cleanly', () {
      final user = _makeUser(
        id: 'guard',
        startDate: DateTime(2026, 6, 1),
        interval: Intervals.month,
        price: 310,
      );
      expect(user.dailyPrice.isFinite, isTrue);
      expect(user.dailyPrice, closeTo(10.0, 0.0001));
    });
  });
}
