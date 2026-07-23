// ignore_for_file: public_member_api_docs, sort_constructors_first
// ignore_for_file: overridden_fields

import 'package:equatable/equatable.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:weider/core/constants/intervals/intervals.dart';
import 'package:weider/core/extension/extension_on_date_time.dart';
import 'package:weider/core/utils/end_date_calc.dart';
import 'package:weider/features/user/data/models/subscription_model/subscription_model.dart';

import '../../../../../core/constants/adapter_keys.dart';

part 'user_model.g.dart';

enum UserStatus { active, deactive }

@HiveType(typeId: AdapterKeys.userModel)
class UserModel extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String? imagePath;

  @HiveField(2)
  final String name;

  @HiveField(3)
  final DateTime startDate;

  // @HiveField(4)  endDate (deleted)
  // final DateTime endDate;

  @HiveField(5)
  final String? phone;

  @HiveField(6)
  final Intervals? intervalTime;

  @HiveField(7)
  final double price;

  @HiveField(8)
  final String? note;

  @HiveField(9)
  final List<SubscriptionModel>? subscriptions;

  const UserModel({
    required this.id,
    this.imagePath,
    required this.name,
    required this.startDate,
    // required this.endDate,
    required this.phone,
    this.intervalTime = Intervals.month,
    required this.price,
    this.note,
    this.subscriptions = const [],
  });

  UserModel copyWith({
    String? id,
    String? imagePath,
    String? name,
    DateTime? startDate,
    DateTime? endDate,
    String? phone,
    Intervals? intervalTime,
    double? price,
    String? note,
    List<SubscriptionModel>? subscriptions,
  }) {
    final subscriptionList = (subscriptions ?? this.subscriptions) ?? [];

    return UserModel(
      id: id ?? this.id,
      imagePath: imagePath ?? this.imagePath,
      name: name ?? this.name,
      startDate: startDate ?? this.startDate,
      phone: phone ?? this.phone,
      intervalTime: intervalTime ?? this.intervalTime,
      price: price ?? this.price,
      note: note ?? this.note,
      subscriptions: List<SubscriptionModel>.from(subscriptionList),
    );
  }

  DateTime get endDate =>
      endDateCalc(startDate, intervalTime ?? Intervals.month);

  bool get isActive {
    return endDate.expireDay > 0;
  }

  /// price of one day
  double get dailyPrice => price / startDate.totalDays(endDate);

  ///* call it when you press on RENEW for any user and get data from userModel
  UserModel addSubscription(SubscriptionModel subscription) {
    return copyWith(
      subscriptions: List<SubscriptionModel>.from(subscriptions ?? [])
        ..add(subscription),
    );
  }

  factory UserModel.create({
    required String name,
    String? imagePath,
    required DateTime startDate,
    required String? phone,
    required Intervals intervalTime,
    required double price,
    String? note,
  }) {
    return UserModel(
      id: Uuid().v1(),
      name: name,
      startDate: startDate,
      imagePath: imagePath,
      phone: phone,
      intervalTime: intervalTime,
      price: price,
      note: note,
    );
  }



  factory UserModel.mock() {
    final startDate = DateTime.now();
    final interval = Intervals.month;
    return UserModel(
      id: "123",
      name: "محمود سعيد سالم",
      startDate: startDate,
      phone: "01552483586",
      intervalTime: interval,
      price: 200,
      subscriptions: [
        SubscriptionModel(
          startDate: DateTime(2025, 5, 6),
          plan: interval,
          price: 200,
        ),
      ],
      note: "فاضل عليه 20 جنيه",
    );
  }

  // @override
  // String toString() {
  //   final String? subscriptionsString = subscriptions
  //       ?.map<String>((e) => e.toString())
  //       .join("\n");
  //   return """\n
  // UserModel(
  //   id: $id,
  //   imagePath: $imagePath,
  //   name: $name,
  //   startDate: $startDate,
  //   endDate: $endDate,
  //   phone: $phone,
  //   intervalTime: $intervalTime,
  //   price: $price,
  //   note: $note,
  //   subscriptions: $subscriptionsString
  // )\n""";
  // }

  @override
  List<Object?> get props => [
    id,
    imagePath,
    name,
    startDate,
    phone,
    intervalTime,
    price,
    note,
    subscriptions,
  ];
}
