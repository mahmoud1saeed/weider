import 'package:equatable/equatable.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:uuid/uuid.dart';
import 'package:weider/core/constants/adapter_keys.dart';

part 'payment_entry.g.dart';

/// Immutable record of a single payment installment on a subscription.
@JsonSerializable()
@HiveType(typeId: AdapterKeys.paymentEntry)
class PaymentEntry extends Equatable {
  @HiveField(0)
  @JsonKey(name: 'id')
  final String id;

  @HiveField(1)
  @JsonKey(name: 'amount')
  final double amount;

  @HiveField(2)
  @JsonKey(name: 'paidAt')
  final DateTime paidAt;

  @HiveField(3)
  @JsonKey(name: 'note')
  final String? note;

  PaymentEntry({
    required this.id,
    required this.amount,
    required DateTime paidAt,
    this.note,
  }) : paidAt = paidAt.toUtc();

  factory PaymentEntry.create({
    String? id,
    required double amount,
    DateTime? paidAt,
    String? note,
  }) {
    return PaymentEntry(
      id: id ?? const Uuid().v4(),
      amount: amount,
      paidAt: (paidAt ?? DateTime.now()).toUtc(),
      note: note,
    );
  }

  PaymentEntry copyWith({
    String? id,
    double? amount,
    DateTime? paidAt,
    String? note,
    bool clearNote = false,
  }) {
    return PaymentEntry(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      paidAt: (paidAt ?? this.paidAt).toUtc(),
      note: clearNote ? null : (note ?? this.note),
    );
  }

  factory PaymentEntry.fromJson(Map<String, dynamic> json) =>
      _$PaymentEntryFromJson(json);

  Map<String, dynamic> toJson() => _$PaymentEntryToJson(this);

  @override
  List<Object?> get props => [id, amount, paidAt.toUtc(), note];
}
