// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:weider/core/constants/intervals/intervals.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/domain/services/payment_mode.dart';

class UserFormDto {
  final String? name;
  final String? phoneNumber;
  final Intervals? intervals;
  final DateTime? startDate;
  final double? price;
  final String? notes;
  final PaymentMode paymentMode;
  final double? initialAmountPaid;
  final DateTime? paymentDueDate;

  UserFormDto({
    this.name,
    this.phoneNumber,
    this.intervals = Intervals.month,
    this.startDate,
    this.price,
    this.notes,
    this.paymentMode = PaymentMode.full,
    this.initialAmountPaid,
    this.paymentDueDate,
  });

  UserFormDto copyWith({
    String? name,
    String? phoneNumber,
    Intervals? intervals,
    DateTime? startDate,
    double? price,
    String? notes,
    PaymentMode? paymentMode,
    double? initialAmountPaid,
    bool clearInitialAmountPaid = false,
    DateTime? paymentDueDate,
    bool clearPaymentDueDate = false,
  }) {
    return UserFormDto(
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      intervals: intervals ?? this.intervals,
      startDate: startDate ?? this.startDate,
      price: price ?? this.price,
      notes: notes ?? this.notes,
      paymentMode: paymentMode ?? this.paymentMode,
      initialAmountPaid: clearInitialAmountPaid
          ? null
          : (initialAmountPaid ?? this.initialAmountPaid),
      paymentDueDate: clearPaymentDueDate
          ? null
          : (paymentDueDate ?? this.paymentDueDate),
    );
  }

  factory UserFormDto.fromUserModel(UserModel user) {
    return UserFormDto(
      name: user.name,
      startDate: user.startDate,
      price: user.price,
      intervals: user.intervalTime!,
      notes: user.note,
      phoneNumber: user.phone,
    );
  }
}
