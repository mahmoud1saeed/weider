import 'package:equatable/equatable.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:uuid/uuid.dart';
import 'package:weider/core/constants/intervals/intervals.dart';
import 'package:weider/core/extension/extension_on_date_time.dart';
import 'package:weider/core/utils/end_date_calc.dart';
import 'package:weider/features/user/data/models/subscription_model/subscription_model.dart';

import '../../../../../core/constants/adapter_keys.dart';
import '../../../../sharing_file/data/helper/csv_parser.dart';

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

  @HiveField(13, defaultValue: false)
  final bool isImageUploaded;

  @HiveField(14, defaultValue: false)
  final bool isUserUploaded;

  @HiveField(15)
  @JsonKey(name: 'imagePublicId')
  final String? imagePublicId;

  @HiveField(16,defaultValue: 0)
  @JsonKey(name: 'version', defaultValue: 0)
  final int version;

  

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
    this.isImageUploaded = false,
    this.isUserUploaded = false, this.imagePublicId, required this.version,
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
    bool? isImageUploaded,
    bool? isUserUploaded,
    String? imagePublicId,
    int? version,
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
      updatedAt: updatedAt ?? this.updatedAt,
      isImageUploaded: isImageUploaded ?? this.isImageUploaded,
      isUserUploaded: isUserUploaded ?? this.isUserUploaded,
      imagePublicId: imagePublicId ?? this.imagePublicId, 
      version: version ?? this.version
    );
  }

  UserModel updateVersion() {
    return copyWith(updatedAt: DateTime.now().toYYYYMMDDdate, version: version + 1);
  }

  UserModel isUpload(bool value) {
    return copyWith(isUserUploaded: value, isImageUploaded: value);
  }

  UserModel addSubscription(SubscriptionModel subscription) {
    return copyWith(
      subscriptions: List<SubscriptionModel>.from(subscriptions ?? [])
        ..add(subscription),
    );
  }
//  'id, name, imageName, imageUrl, startDate, endDate, phone, intervalTime, price, note, createdAt, updatedAt, isImageUploaded, isUserUploaded, imagePublicId, version';

//  'id, name, imageName, startDate, endDate, phone, intervalTime, price, note, createdAt, updatedAt, isImageUploaded',

  factory UserModel.fromCsv(Map<String, dynamic> row) {
    return UserModel(
      id: CsvParser.parseString(row['id'], fieldName: "id"),
      name: CsvParser.parseString(row['name'], fieldName: "name"),
      imageName: row['imageName'] as String?,
      imagePath: row['imageUrl'] as String?,
      startDate: CsvParser.parseDateTime(
        row['startDate'],
        fieldName: "startDate",
      ),
      phone: row['phone'] as String?,
      intervalTime: CsvParser.parseInterval(
        row['intervalTime'],
        fieldName: "intervalTime",
      ),
      price: CsvParser.parseDouble(row['price'], fieldName: "price"),
      note: row['note'] as String?,
      createdAt: CsvParser.parseDateTime(
        row['createdAt'],
        fieldName: "createdAt",
      ),
      updatedAt: CsvParser.parseDateTime(
        row['updatedAt'],
        fieldName: "updatedAt",
      ),
      isImageUploaded: CsvParser.parseBool(
        row['isImageUploaded'],
        fieldName: 'isImageUploaded',
      ),
      isUserUploaded: CsvParser.parseBool(
        row['isUserUploaded'],
        fieldName: 'isUserUploaded',
      ),
      imagePublicId: row['imagePublicId'] as String?, 
      version: CsvParser.parseInt(row['version'], fieldName: 'version'),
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
version: 0
      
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
    isImageUploaded,
    isUserUploaded,
    imagePublicId,
    version
  ];
}

extension UserModelExtensions on UserModel {
  DateTime get endDate =>
      calcSubscriptonEndDate(startDate, intervalTime ?? Intervals.month);

  bool get isActive => endDate.expireDay > 0;

  double get dailyPrice => price / startDate.totalDays(endDate);

  /// `user_model` has info of `subscription` needed so
  ///
  /// applied to `Information Expert` from `GRASP` guidlines
  ///
  /// this is the right place
  SubscriptionModel get toSubscription => SubscriptionModel(
    startDate: startDate,
    intervalMonths: intervalTime!,
    price: price,
  );

  bool get isUploaded => isUserUploaded && isImageUploaded;
}
