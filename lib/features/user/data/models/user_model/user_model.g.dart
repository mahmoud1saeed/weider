// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserModelAdapter extends TypeAdapter<UserModel> {
  @override
  final int typeId = 1;

  @override
  UserModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserModel(
      id: fields[0] as String,
      imagePath: fields[1] as String?,
      name: fields[2] as String,
      startDate: fields[3] as DateTime,
      phone: fields[5] as String?,
      intervalTime: fields[6] as Intervals?,
      price: fields[7] as double,
      note: fields[8] as String?,
      subscriptions: (fields[9] as List?)?.cast<SubscriptionModel>(),
      imageName: fields[10] as String?,
      updatedAt: fields[11] as DateTime?,
      createdAt: fields[12] as DateTime?,
      isImageUploaded: fields[13] == null ? false : fields[13] as bool,
      isUserUploaded: fields[14] == null ? false : fields[14] as bool,
      imagePublicId: fields[15] as String?,
      version: fields[16] == null ? 0 : fields[16] as int,
      isDeleted: fields[17] == null ? false : fields[17] as bool,
      deletedAt: fields[18] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, UserModel obj) {
    writer
      ..writeByte(18)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.imagePath)
      ..writeByte(2)
      ..write(obj.name)
      ..writeByte(3)
      ..write(obj.startDate)
      ..writeByte(5)
      ..write(obj.phone)
      ..writeByte(6)
      ..write(obj.intervalTime)
      ..writeByte(7)
      ..write(obj.price)
      ..writeByte(8)
      ..write(obj.note)
      ..writeByte(9)
      ..write(obj.subscriptions)
      ..writeByte(10)
      ..write(obj.imageName)
      ..writeByte(11)
      ..write(obj.updatedAt)
      ..writeByte(12)
      ..write(obj.createdAt)
      ..writeByte(13)
      ..write(obj.isImageUploaded)
      ..writeByte(14)
      ..write(obj.isUserUploaded)
      ..writeByte(15)
      ..write(obj.imagePublicId)
      ..writeByte(16)
      ..write(obj.version)
      ..writeByte(17)
      ..write(obj.isDeleted)
      ..writeByte(18)
      ..write(obj.deletedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserModel _$UserModelFromJson(Map<String, dynamic> json) => UserModel(
      id: json['id'] as String,
      imagePath: json['imageUrl'] as String?,
      name: json['name'] as String,
      startDate: DateTime.parse(json['startDate'] as String),
      phone: json['phone'] as String?,
      intervalTime:
          $enumDecodeNullable(_$IntervalsEnumMap, json['intervalMonths']) ??
              Intervals.month,
      price: (json['price'] as num).toDouble(),
      note: json['note'] as String?,
      subscriptions: (json['subscriptions'] as List<dynamic>?)
              ?.map(
                  (e) => SubscriptionModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      imageName: json['imageName'] as String?,
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      isImageUploaded: json['isImageUploaded'] as bool? ?? false,
      isUserUploaded: json['isUserUploaded'] as bool? ?? false,
      imagePublicId: json['imagePublicId'] as String?,
      version: (json['version'] as num?)?.toInt() ?? 0,
      isDeleted: json['isDeleted'] as bool? ?? false,
      deletedAt: json['deletedAt'] == null
          ? null
          : DateTime.parse(json['deletedAt'] as String),
    );

Map<String, dynamic> _$UserModelToJson(UserModel instance) => <String, dynamic>{
      'id': instance.id,
      'imageUrl': instance.imagePath,
      'name': instance.name,
      'startDate': instance.startDate.toIso8601String(),
      'phone': instance.phone,
      'intervalMonths': _$IntervalsEnumMap[instance.intervalTime],
      'price': instance.price,
      'note': instance.note,
      'subscriptions': instance.subscriptions?.map((e) => e.toJson()).toList(),
      'imageName': instance.imageName,
      'updatedAt': instance.updatedAt?.toIso8601String(),
      'createdAt': instance.createdAt?.toIso8601String(),
      'isImageUploaded': instance.isImageUploaded,
      'isUserUploaded': instance.isUserUploaded,
      'imagePublicId': instance.imagePublicId,
      'version': instance.version,
      'isDeleted': instance.isDeleted,
      'deletedAt': instance.deletedAt?.toIso8601String(),
    };

const _$IntervalsEnumMap = {
  Intervals.month: 1,
  Intervals.threeMonth: 3,
  Intervals.sixMonth: 6,
  Intervals.year: 12,
};
