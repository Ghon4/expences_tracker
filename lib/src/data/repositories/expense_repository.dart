import 'dart:async';

import 'package:hive/hive.dart';

import '../data_sources/hive_box_names.dart';
import '../models/models.dart';

abstract class ExpenseRepository {
  Future<void> init();

  Stream<List<Expense>> watchAll();

  Future<List<Expense>> fetch({
    int page = 0,
    int pageSize = 10,
    FilterRange? filter,
  });

  Future<void> save(Expense expense);

  Future<void> delete(String id);

  double sumForCurrency(String currencyCode, Iterable<Expense> expenses);
}

class HiveExpenseRepository implements ExpenseRepository {
  HiveExpenseRepository({Future<Box<Expense>> Function()? openBox})
    : _openBox =
          openBox ?? (() => Hive.openBox<Expense>(HiveBoxNames.expenses));

  final Future<Box<Expense>> Function() _openBox;
  Box<Expense>? _box;

  Future<Box<Expense>> _ensureBox() async {
    return _box ??= await _openBox();
  }

  @override
  Future<void> init() => _ensureBox();

  @override
  Stream<List<Expense>> watchAll() async* {
    final box = await _ensureBox();
    yield box.values.toList();
    yield* box.watch().map((_) => box.values.toList());
  }

  @override
  Future<List<Expense>> fetch({
    int page = 0,
    int pageSize = 10,
    FilterRange? filter,
  }) async {
    final box = await _ensureBox();
    var values = box.values.toList();

    if (filter != null) {
      values = values
          .where(
            (expense) =>
                !expense.date.isBefore(filter.start) &&
                !expense.date.isAfter(filter.end),
          )
          .toList();
    }

    values.sort((a, b) => b.date.compareTo(a.date));

    final start = page * pageSize;
    if (start >= values.length) return [];
    return values.skip(start).take(pageSize).toList();
  }

  @override
  Future<void> save(Expense expense) async {
    final box = await _ensureBox();
    await box.put(expense.id, expense.copyWith(updatedAt: DateTime.now()));
  }

  @override
  Future<void> delete(String id) async {
    final box = await _ensureBox();
    await box.delete(id);
  }

  @override
  double sumForCurrency(String currencyCode, Iterable<Expense> expenses) {
    return expenses
        .where((expense) => expense.currencyCode == currencyCode)
        .fold(0, (sum, expense) => sum + expense.amount);
  }
}
