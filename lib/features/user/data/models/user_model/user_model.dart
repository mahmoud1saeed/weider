import 'package:equatable/equatable.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:uuid/uuid.dart';
import 'package:weider/core/constants/intervals/intervals.dart';
import 'package:weider/core/extension/extension_on_date_time.dart';
import 'package:weider/core/utils/end_date_calc.dart';
import 'package:weider/features/user/data/models/subscription_model/subscription_model.dart';

import '../../../../../core/constants/adapter_keys.dart';

part 'user_model.g.dart';

enum UserStatus { active, deactive }

@JsonSerializable(explicitToJson: true)
@HiveType(typeId: AdapterKeys.userModel)
class UserModel extends Equatable {
  @HiveField(0)
  @JsonKey(name: 'id')
  final String id;

  @HiveField(1)
  @JsonKey(name: 'imageUrl')
  final String? imagePath;

  @HiveField(2)
  @JsonKey(name: 'name')
  final String name;

  @HiveField(3)
  @JsonKey(name: 'startDate')
  final DateTime startDate;

  // @HiveField(4)  endDate (deleted)
  // final DateTime endDate;

  @HiveField(5)
  @JsonKey(name: 'phone')
  final String? phone;

  @HiveField(6)
  @JsonKey(name: 'intervalMonths')
  final Intervals? intervalTime;

  @HiveField(7)
  @JsonKey(name: 'price')
  final double price;

  @HiveField(8)
  @JsonKey(name: 'note')
  final String? note;

  @HiveField(9)
  @JsonKey(name: 'subscriptions')
  final List<SubscriptionModel>? subscriptions;

  @HiveField(10)
  final String? imageName;

  @HiveField(11)
  @JsonKey(name: 'updatedAt')
  final DateTime? updatedAt;

  @HiveField(12)
  @JsonKey(name: 'createdAt')
  final DateTime? createdAt;

  const UserModel({
    required this.id,
    this.imagePath,
    required this.name,
    required this.startDate,
    required this.phone,
    this.intervalTime = Intervals.month,
    required this.price,
    this.note,
    this.subscriptions = const [],
    this.imageName,
    this.updatedAt,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  ///- [ Note ]: each time, `copyWith` used , `updatedAt` changes with time of changed happened
  UserModel copyWith({
    String? id,
    String? imagePath,
    String? imageName,
    String? name,
    DateTime? startDate,
    String? phone,
    Intervals? intervalTime,
    double? price,
    String? note,
    List<SubscriptionModel>? subscriptions,
    DateTime? createdAt,
    DateTime? updatedAt,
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
      imageName: imageName ?? this.imageName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now().toYYYYMMDDdate,
    );
  }

  UserModel addSubscription(SubscriptionModel subscription) {
    return copyWith(
      subscriptions: List<SubscriptionModel>.from(subscriptions ?? [])
        ..add(subscription),
    );
  }

  //      'id, name, imageName, startDate, endDate, phone, intervalTime, price, note, createdAt, updatedAt',

  factory UserModel.fromCsv(Map<String, dynamic> row) {
    return UserModel(
      id: row['id'] as String,
      name: row['name'] as String,
      imageName: row['imageName'] as String?,
      imagePath: row['imageUrl'] as String?,
      startDate: DateTime.parse(row['startDate'] as String),
      phone: row['phone'] as String?,
      intervalTime: Intervals.values.firstWhere(
        (element) => element.intervalByMonth == (int.parse(row['intervalTime'])),
      ),
      price: double.parse(row['price'] as String),
      note: row['note'] as String?,
      createdAt: DateTime.parse(row['createdAt'] as String),
      updatedAt: DateTime.parse(row['updatedAt'] as String),
    );
  }

  ///- `createdAt` and `updatedAt` are automatic take a current date
  factory UserModel.create({
    required String name,
    String? imageName,
    required DateTime startDate,
    required String? phone,
    required Intervals intervalTime,
    required double price,
    String? note,
  }) {
    final now = DateTime.now().toYYYYMMDDdate;
    return UserModel(
      id: const Uuid().v1(),
      name: name,
      startDate: startDate,
      imageName: imageName,

      phone: phone,
      intervalTime: intervalTime,
      price: price,
      note: note,
      createdAt: now,
      updatedAt: now,
    );
  }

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
    imageName,
    createdAt,
    updatedAt,
  ];
}

extension UserModelExtensions on UserModel {
  DateTime get endDate =>
      endDateCalc(startDate, intervalTime ?? Intervals.month);

  bool get isActive => endDate.expireDay > 0;

  double get dailyPrice => price / startDate.totalDays(endDate);
}
