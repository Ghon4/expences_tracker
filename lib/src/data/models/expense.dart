// ignore_for_file: must_be_immutable

import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

part 'expense.g.dart';

@HiveType(typeId: 4)
enum ExpenseKind {
  @HiveField(0)
  expense,
  @HiveField(1)
  income,
}

@HiveType(typeId: 0)
class Expense extends HiveObject with EquatableMixin {
  Expense({
    required this.id,
    required this.categoryId,
    required this.amount,
    required this.currencyCode,
    required this.usdAmount,
    required this.date,
    this.receiptPath,
    this.notes,
    this.kind = ExpenseKind.expense,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String categoryId;

  /// Original amount entered by the user in [currencyCode].
  @HiveField(2)
  final double amount;

  @HiveField(3)
  final String currencyCode;

  /// Amount converted to USD at save time.
  @HiveField(4)
  final double usdAmount;

  @HiveField(5)
  final DateTime date;

  @HiveField(6)
  final String? receiptPath;

  @HiveField(7)
  final String? notes;

  @HiveField(8)
  final DateTime createdAt;

  @HiveField(9)
  final DateTime updatedAt;

  @HiveField(10)
  final ExpenseKind kind;

  Expense copyWith({
    String? id,
    String? categoryId,
    double? amount,
    String? currencyCode,
    double? usdAmount,
    DateTime? date,
    String? receiptPath,
    String? notes,
    ExpenseKind? kind,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Expense(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      amount: amount ?? this.amount,
      currencyCode: currencyCode ?? this.currencyCode,
      usdAmount: usdAmount ?? this.usdAmount,
      date: date ?? this.date,
      receiptPath: receiptPath ?? this.receiptPath,
      notes: notes ?? this.notes,
      kind: kind ?? this.kind,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
    id,
    categoryId,
    amount,
    currencyCode,
    usdAmount,
    date,
    receiptPath,
    notes,
    createdAt,
    updatedAt,
    kind,
  ];
}
