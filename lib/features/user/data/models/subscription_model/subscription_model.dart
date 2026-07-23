import 'package:hive_flutter/hive_flutter.dart';
import 'package:weider/core/constants/intervals/intervals.dart';

import '../../../../../core/constants/adapter_keys.dart';
import '../../../../../core/utils/end_date_calc.dart';
part 'subscription_model.g.dart';

@HiveType(typeId: AdapterKeys.subscription)
class SubscriptionModel {
  @HiveField(0)
  final DateTime startDate;
  @HiveField(1)
  final Intervals plan;
  @HiveField(2)
  final double price;

  SubscriptionModel({
    required this.startDate,
    required this.plan,
    required this.price,
  });

  DateTime get endDate => endDateCalc(startDate, plan);

  @override
  String toString() {
    return """
StartDate: $startDate,
Interval: ${plan.intervalByMonth},
Price: $price
""";
}
}
