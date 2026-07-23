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
    );
  }

  @override
  void write(BinaryWriter writer, UserModel obj) {
    writer
      ..writeByte(9)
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
      ..write(obj.subscriptions);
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
