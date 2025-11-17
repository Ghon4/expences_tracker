// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ExpenseAdapter extends TypeAdapter<Expense> {
  @override
  final int typeId = 0;

  @override
  Expense read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Expense(
      id: fields[0] as String,
      categoryId: fields[1] as String,
      amount: fields[2] as double,
      currencyCode: fields[3] as String,
      usdAmount: fields[4] as double,
      date: fields[5] as DateTime,
      receiptPath: fields[6] as String?,
      notes: fields[7] as String?,
      kind: fields[10] as ExpenseKind,
      createdAt: fields[8] as DateTime?,
      updatedAt: fields[9] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, Expense obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.categoryId)
      ..writeByte(2)
      ..write(obj.amount)
      ..writeByte(3)
      ..write(obj.currencyCode)
      ..writeByte(4)
      ..write(obj.usdAmount)
      ..writeByte(5)
      ..write(obj.date)
      ..writeByte(6)
      ..write(obj.receiptPath)
      ..writeByte(7)
      ..write(obj.notes)
      ..writeByte(8)
      ..write(obj.createdAt)
      ..writeByte(9)
      ..write(obj.updatedAt)
      ..writeByte(10)
      ..write(obj.kind);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ExpenseKindAdapter extends TypeAdapter<ExpenseKind> {
  @override
  final int typeId = 4;

  @override
  ExpenseKind read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ExpenseKind.expense;
      case 1:
        return ExpenseKind.income;
      default:
        return ExpenseKind.expense;
    }
  }

  @override
  void write(BinaryWriter writer, ExpenseKind obj) {
    switch (obj) {
      case ExpenseKind.expense:
        writer.writeByte(0);
        break;
      case ExpenseKind.income:
        writer.writeByte(1);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseKindAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
