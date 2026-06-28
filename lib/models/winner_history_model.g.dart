// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'winner_history_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class WinnerHistoryModelAdapter extends TypeAdapter<WinnerHistoryModel> {
  @override
  final int typeId = 3;

  @override
  WinnerHistoryModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WinnerHistoryModel(
      monthIndex: fields[0] as int,
      memberId: fields[1] as String,
      dateWon: fields[2] as DateTime,
      amountWon: fields[3] as double,
      poolId: fields[4] as String,
      remark: fields[5] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, WinnerHistoryModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.monthIndex)
      ..writeByte(1)
      ..write(obj.memberId)
      ..writeByte(2)
      ..write(obj.dateWon)
      ..writeByte(3)
      ..write(obj.amountWon)
      ..writeByte(4)
      ..write(obj.poolId)
      ..writeByte(5)
      ..write(obj.remark);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WinnerHistoryModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
