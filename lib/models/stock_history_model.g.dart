// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stock_history_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class StockHistoryModelAdapter extends TypeAdapter<StockHistoryModel> {
  @override
  final int typeId = 3;

  @override
  StockHistoryModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return StockHistoryModel(
      productId: fields[0] as String,
      change: fields[1] as int,
      timestamp: fields[2] as DateTime,
      note: fields[3] as String,
    );
  }

  @override
  void write(BinaryWriter writer, StockHistoryModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.productId)
      ..writeByte(1)
      ..write(obj.change)
      ..writeByte(2)
      ..write(obj.timestamp)
      ..writeByte(3)
      ..write(obj.note);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StockHistoryModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
