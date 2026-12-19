// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_entry.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PaymentEntryAdapter extends TypeAdapter<PaymentEntry> {
  @override
  final int typeId = 6;

  @override
  PaymentEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PaymentEntry(
      id: fields[0] as String,
      amount: fields[1] as double,
      paidAt: fields[2] as DateTime,
      note: fields[3] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, PaymentEntry obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.amount)
      ..writeByte(2)
      ..write(obj.paidAt)
      ..writeByte(3)
      ..write(obj.note);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaymentEntryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentEntry _$PaymentEntryFromJson(Map<String, dynamic> json) => PaymentEntry(
      id: json['id'] as String,
      amount: (json['amount'] as num).toDouble(),
      paidAt: DateTime.parse(json['paidAt'] as String),
      note: json['note'] as String?,
    );

Map<String, dynamic> _$PaymentEntryToJson(PaymentEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'amount': instance.amount,
      'paidAt': instance.paidAt.toIso8601String(),
      'note': instance.note,
    };
