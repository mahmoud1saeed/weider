import 'package:weider/l10n/app_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:weider/core/constants/adapter_keys.dart';

part 'intervals.g.dart';

@HiveType(typeId: AdapterKeys.intervals)
enum Intervals {
  @HiveField(0)
  month("1 month", 1),

  @HiveField(1)
  threeMonth("3 month", 3),

  @HiveField(2)
  sixMonth("6 month", 6),

  @HiveField(3)
  year("12 month", 12);

  final String intervalName;
  final int intervalByMonth;
  const Intervals(this.intervalName, this.intervalByMonth);

  String label(AppLocalizations l10n) {
    switch (this) {
      case Intervals.month:
        return l10n.oneMonthPlan;
      case Intervals.threeMonth:
        return l10n.threeMonthPlan;
      case Intervals.sixMonth:
        return l10n.sixMonthPlan;
      case Intervals.year:
        return l10n.twelveMonthPlan;
    }
  }

  /// 🔸 تحويل القيمة إلى Map (عشان تحفظها في JSON)
  Map<String, dynamic> toMap() {
    return {'name': intervalName, 'months': intervalByMonth};
  }

  /// 🔸 إنشاء Enum من Map
  static Intervals fromMap(Map<String, dynamic> map) {
    final int months = map['months'];

    // نختار القيمة بناءً على عدد الشهور
    switch (months) {
      case 1:
        return Intervals.month;
      case 3:
        return Intervals.threeMonth;
      case 6:
        return Intervals.sixMonth;
      case 12:
        return Intervals.year;
      default:
        throw ArgumentError('Invalid interval months: $months');
    }
  }

  /// 🔸 طريقة إضافية (لو بتحب تتعامل بالنص)
  static Intervals fromName(String name) {
    return Intervals.values.firstWhere(
      (e) => e.intervalName == name,
      orElse: () => Intervals.month,
    );
  }
}
