import 'package:json_annotation/json_annotation.dart';
import 'package:weider/l10n/app_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:weider/core/constants/adapter_keys.dart';

part 'intervals.g.dart';
@JsonEnum( valueField: 'intervalByMonth')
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



  /// 🔸 طريقة إضافية (لو بتحب تتعامل بالنص)
  static Intervals fromName(String name) {
    return Intervals.values.firstWhere(
      (e) => e.intervalName == name,
      orElse: () => Intervals.month,
    );
  }
  static Intervals fromValue(int? value) {
    return Intervals.values.firstWhere(
      (e) => e.intervalByMonth == value,
      orElse: () => Intervals.month,
    );
  }
}
