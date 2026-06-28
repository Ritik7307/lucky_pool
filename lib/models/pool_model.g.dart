// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pool_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PoolModelAdapter extends TypeAdapter<PoolModel> {
  @override
  final int typeId = 0;

  @override
  PoolModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PoolModel(
      id: fields[0] as String,
      name: fields[1] as String,
      contributionAmount: fields[2] as double,
      totalMonths: fields[3] as int,
      startMonth: fields[4] as int,
      startYear: fields[5] as int,
      currentMonthIndex: fields[6] as int,
      isCompleted: fields[7] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, PoolModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.contributionAmount)
      ..writeByte(3)
      ..write(obj.totalMonths)
      ..writeByte(4)
      ..write(obj.startMonth)
      ..writeByte(5)
      ..write(obj.startYear)
      ..writeByte(6)
      ..write(obj.currentMonthIndex)
      ..writeByte(7)
      ..write(obj.isCompleted);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PoolModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
