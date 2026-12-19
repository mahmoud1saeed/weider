import 'package:equatable/equatable.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:weider/core/constants/intervals/intervals.dart';
import 'package:weider/features/user/data/models/payment_entry/payment_entry.dart';

import '../../../../../core/constants/adapter_keys.dart';
import '../../../../../core/utils/end_date_calc.dart';

part 'subscription_model.g.dart';

/// Derived settlement state for a subscription.
enum PaymentStatus { paid, partial, unpaid }

@JsonSerializable(explicitToJson: true, createJsonKeys: true)
@HiveType(typeId: AdapterKeys.subscription)
class SubscriptionModel extends Equatable {
  static const double _settlementEpsilon = 1e-9;

  @HiveField(0)
  @JsonKey(name: 'startDate')
  final DateTime startDate;

  @HiveField(1)
  @JsonKey(name: 'intervalMonths')
  final Intervals intervalMonths;

  @HiveField(2)
  @JsonKey(name: 'price')
  final double price;

  /// Null for legacy records (treated as fully paid at [price]).
  /// An empty list represents an explicitly deferred/unpaid subscription.
  @HiveField(3)
  @JsonKey(name: 'payments')
  final List<PaymentEntry>? payments;

  /// Optional due date for remaining balance; never required.
  @HiveField(4)
  @JsonKey(name: 'paymentDueDate')
  final DateTime? paymentDueDate;

  const SubscriptionModel({
    required this.startDate,
    required this.intervalMonths,
    required this.price,
    this.payments,
    this.paymentDueDate,
  });

  double get amountPaid {
    final entries = payments;
    if (entries == null) return price;
    var total = 0.0;
    for (final entry in entries) {
      total += entry.amount;
    }
    return total;
  }

  double get remainingAmount =>
      (price - amountPaid).clamp(0.0, double.infinity);

  double get advanceBalance => (amountPaid - price).clamp(0.0, double.infinity);

  PaymentStatus get paymentStatus {
    if (payments == null) return PaymentStatus.paid;
    final paid = amountPaid;
    if (paid + _settlementEpsilon >= price) return PaymentStatus.paid;
    if (paid <= 0) return PaymentStatus.unpaid;
    return PaymentStatus.partial;
  }

  SubscriptionModel copyWith({
    DateTime? startDate,
    Intervals? intervalMonths,
    double? price,
    List<PaymentEntry>? payments,
    bool clearPayments = false,
    DateTime? paymentDueDate,
    bool clearPaymentDueDate = false,
  }) {
    final nextPayments = clearPayments
        ? null
        : (payments ?? this.payments) == null
        ? null
        : List<PaymentEntry>.unmodifiable(payments ?? this.payments!);

    return SubscriptionModel(
      startDate: startDate ?? this.startDate,
      intervalMonths: intervalMonths ?? this.intervalMonths,
      price: price ?? this.price,
      payments: nextPayments,
      paymentDueDate: clearPaymentDueDate
          ? null
          : (paymentDueDate ?? this.paymentDueDate),
    );
  }

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionModelFromJson(json);

  /// Connect the generated [_$SubscriptionModelToJson] function to the `toJson` method.
  Map<String, dynamic> toJson() => _$SubscriptionModelToJson(this);

  @override
  List<Object?> get props => [
    startDate,
    intervalMonths,
    price,
    payments,
    paymentDueDate,
  ];
}

extension SubscriptionModelExtension on SubscriptionModel {
  DateTime get endDate => calcSubscriptonEndDate(startDate, intervalMonths);
}
