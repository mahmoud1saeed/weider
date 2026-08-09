// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:weider/core/constants/intervals/intervals.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';

class UserFormDto {
  final String? name;
  final String? phoneNumber;
  final Intervals? intervals;
  final DateTime? startDate;
  final double? price;
  final String? notes;

  UserFormDto({
    this.name,
    this.phoneNumber,
    this.intervals = Intervals.month,
    this.startDate,
    this.price,
    this.notes,
  });

  UserFormDto copyWith({
    String? name,
    String? phoneNumber,
    Intervals? intervals,
    DateTime? startDate,
    double? price,
    String? notes,
  }) {
    return UserFormDto(
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      intervals: intervals ?? this.intervals,
      startDate: startDate ?? this.startDate,
      price: price ?? this.price,
      notes: notes ?? this.notes,
    );
  }

  factory UserFormDto.fromUserModel(UserModel user) {
    return UserFormDto(
      name: user.name,
      startDate: user.startDate,
      price: user.price,
      intervals: user.intervalTime!,
      notes: user.note,
      phoneNumber: user.phone
    );
  }
}
