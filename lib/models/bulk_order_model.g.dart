// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bulk_order_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class BulkOrderModelAdapter extends TypeAdapter<BulkOrderModel> {
  @override
  final int typeId = 3;

  @override
  BulkOrderModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BulkOrderModel(
      id: fields[0] as String,
      customerName: fields[1] as String,
      contact: fields[2] as String,
      quantity: fields[3] as String,
      notes: fields[4] as String,
      status: fields[5] as String,
      createdAt: fields[6] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, BulkOrderModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.customerName)
      ..writeByte(2)
      ..write(obj.contact)
      ..writeByte(3)
      ..write(obj.quantity)
      ..writeByte(4)
      ..write(obj.notes)
      ..writeByte(5)
      ..write(obj.status)
      ..writeByte(6)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BulkOrderModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
