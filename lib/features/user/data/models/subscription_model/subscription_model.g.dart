// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SubscriptionModelAdapter extends TypeAdapter<SubscriptionModel> {
  @override
  final int typeId = 3;

  @override
  SubscriptionModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SubscriptionModel(
      startDate: fields[0] as DateTime,
      intervalMonths: fields[1] as Intervals,
      price: fields[2] as double,
      payments: (fields[3] as List?)?.cast<PaymentEntry>(),
      paymentDueDate: fields[4] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, SubscriptionModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.startDate)
      ..writeByte(1)
      ..write(obj.intervalMonths)
      ..writeByte(2)
      ..write(obj.price)
      ..writeByte(3)
      ..write(obj.payments)
      ..writeByte(4)
      ..write(obj.paymentDueDate);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubscriptionModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SubscriptionModel _$SubscriptionModelFromJson(Map<String, dynamic> json) =>
    SubscriptionModel(
      startDate: DateTime.parse(json['startDate'] as String),
      intervalMonths: $enumDecode(_$IntervalsEnumMap, json['intervalMonths']),
      price: (json['price'] as num).toDouble(),
      payments: (json['payments'] as List<dynamic>?)
          ?.map((e) => PaymentEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      paymentDueDate: json['paymentDueDate'] == null
          ? null
          : DateTime.parse(json['paymentDueDate'] as String),
    );

Map<String, dynamic> _$SubscriptionModelToJson(SubscriptionModel instance) =>
    <String, dynamic>{
      'startDate': instance.startDate.toIso8601String(),
      'intervalMonths': _$IntervalsEnumMap[instance.intervalMonths]!,
      'price': instance.price,
      'payments': instance.payments?.map((e) => e.toJson()).toList(),
      'paymentDueDate': instance.paymentDueDate?.toIso8601String(),
    };

const _$IntervalsEnumMap = {
  Intervals.month: 1,
  Intervals.threeMonth: 3,
  Intervals.sixMonth: 6,
  Intervals.year: 12,
};
