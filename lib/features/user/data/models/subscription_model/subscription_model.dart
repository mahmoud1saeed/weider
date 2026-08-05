import 'package:hive_flutter/hive_flutter.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:weider/core/constants/intervals/intervals.dart';

import '../../../../../core/constants/adapter_keys.dart';
import '../../../../../core/utils/end_date_calc.dart';

part 'subscription_model.g.dart';

@JsonSerializable(explicitToJson: true, createJsonKeys: true)
@HiveType(typeId: AdapterKeys.subscription)
class SubscriptionModel {
  @HiveField(0)
  @JsonKey(name: 'startDate')
  final DateTime startDate;

  @HiveField(1)
  @JsonKey(name: 'intervalMonths')
  final Intervals intervalMonths;

  @HiveField(2)
  @JsonKey(name: 'price')
  final double price;

  SubscriptionModel({
    required this.startDate,
    required this.intervalMonths,
    required this.price,
  });

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionModelFromJson(json);

  /// Connect the generated [_$SubscriptionModelToJson] function to the `toJson` method.
  Map<String, dynamic> toJson() => _$SubscriptionModelToJson(this);
}

extension SubscriptionModelExtension on SubscriptionModel {
  DateTime get endDate => calcSubscriptonEndDate(startDate, intervalMonths);
}
