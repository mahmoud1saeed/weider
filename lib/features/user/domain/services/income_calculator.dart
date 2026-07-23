import '../../../../core/utils/date_range_utils.dart';
import '../../data/models/user_model/user_model.dart';

class IncomeCalculator {
  static double _monthlyUserIncome(UserModel user, DateTime month) {
    final monthStart = DateTime(month.year, month.month, 1);

    // آخر يوم في الشهر
    final monthEnd = DateTime(month.year, month.month + 1, 0);

    final overlapDays = DateRangeUtils.overlapDays(
      start1: user.startDate,
      end1: user.endDate,
      start2: monthStart,
      end2: monthEnd,
    );

    if (overlapDays == 0) {
      return 0;
    }

    return user.dailyPrice * overlapDays;
  }

  static double monthlyIncome(Iterable<UserModel> users, DateTime month) {
    final total = users.fold(
      0.0,
      (sum, user) => sum + _monthlyUserIncome(user, month),
    );

    return total;
  }
}
