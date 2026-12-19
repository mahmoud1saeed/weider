// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_log_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class NotificationLogModelAdapter extends TypeAdapter<NotificationLogModel> {
  @override
  final int typeId = 7;

  @override
  NotificationLogModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return NotificationLogModel(
      id: fields[0] as String,
      notificationId: fields[1] as int,
      title: fields[2] as String,
      body: fields[3] as String,
      scheduledAt: fields[4] as DateTime,
      userId: fields[5] as String?,
      type: fields[6] as String,
      isRead: fields[7] == null ? false : fields[7] as bool,
      isDismissed: fields[8] == null ? false : fields[8] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, NotificationLogModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.notificationId)
      ..writeByte(2)
      ..write(obj.title)
      ..writeByte(3)
      ..write(obj.body)
      ..writeByte(4)
      ..write(obj.scheduledAt)
      ..writeByte(5)
      ..write(obj.userId)
      ..writeByte(6)
      ..write(obj.type)
      ..writeByte(7)
      ..write(obj.isRead)
      ..writeByte(8)
      ..write(obj.isDismissed);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NotificationLogModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
