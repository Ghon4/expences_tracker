// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'filter_range.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FilterRangeAdapter extends TypeAdapter<FilterRange> {
  @override
  final int typeId = 3;

  @override
  FilterRange read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FilterRange(
      id: fields[0] as String,
      label: fields[1] as String,
      start: fields[2] as DateTime,
      end: fields[3] as DateTime,
      isCustom: fields[4] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, FilterRange obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.label)
      ..writeByte(2)
      ..write(obj.start)
      ..writeByte(3)
      ..write(obj.end)
      ..writeByte(4)
      ..write(obj.isCustom);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FilterRangeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
