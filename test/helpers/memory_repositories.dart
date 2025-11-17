import 'dart:async';

import 'package:expences_tracker/src/data/models/models.dart';
import 'package:expences_tracker/src/data/repositories/repositories.dart';

class MemoryExpenseRepository implements ExpenseRepository {
  MemoryExpenseRepository({List<Expense>? seed}) {
    _expenses = List<Expense>.from(seed ?? []);
    _controller.onListen = () => _controller.add(List.of(_expenses));
  }

  late List<Expense> _expenses;
  final _controller = StreamController<List<Expense>>.broadcast();

  @override
  Future<void> delete(String id) async {
    _expenses.removeWhere((expense) => expense.id == id);
    _controller.add(List.of(_expenses));
  }

  @override
  Future<List<Expense>> fetch({
    int page = 0,
    int pageSize = 10,
    FilterRange? filter,
  }) async {
    var data = List<Expense>.from(_expenses);
    if (filter != null) {
      data = data
          .where(
            (expense) =>
                !expense.date.isBefore(filter.start) &&
                !expense.date.isAfter(filter.end),
          )
          .toList();
    }
    final start = page * pageSize;
    if (start >= data.length) return [];
    return data.skip(start).take(pageSize).toList();
  }

  @override
  Future<void> init() async {}

  @override
  Future<void> save(Expense expense) async {
    final index = _expenses.indexWhere((item) => item.id == expense.id);
    if (index == -1) {
      _expenses.add(expense);
    } else {
      _expenses[index] = expense;
    }
    _controller.add(List.of(_expenses));
  }

  @override
  double sumForCurrency(String currencyCode, Iterable<Expense> expenses) {
    return expenses
        .where((expense) => expense.currencyCode == currencyCode)
        .fold(0, (sum, expense) => sum + expense.amount);
  }

  @override
  Stream<List<Expense>> watchAll() => _controller.stream;
}

class MemoryCategoryRepository implements CategoryRepository {
  MemoryCategoryRepository({List<Category>? seed}) {
    _categories = List<Category>.from(seed ?? []);
    _controller.onListen = () => _controller.add(List.of(_categories));
  }

  late List<Category> _categories;
  final _controller = StreamController<List<Category>>.broadcast();

  @override
  Future<List<Category>> all() async => _categories;

  @override
  Future<void> delete(String id) async {
    _categories.removeWhere((category) => category.id == id);
    _controller.add(List.of(_categories));
  }

  @override
  Future<void> ensureDefaults(List<Category> defaults) async {}

  @override
  Future<void> init() async {}

  @override
  Future<void> upsert(Category category) async {
    final index = _categories.indexWhere((item) => item.id == category.id);
    if (index == -1) {
      _categories.add(category);
    } else {
      _categories[index] = category;
    }
    _controller.add(List.of(_categories));
  }

  @override
  Stream<List<Category>> watchAll() => _controller.stream;
}

class MemoryCurrencyRepository implements CurrencyRepository {
  MemoryCurrencyRepository({this.currencies = const ['EGP', 'USD']});

  final List<String> currencies;

  @override
  Future<double> convert({
    required double amount,
    required String from,
    required String to,
  }) async {
    return amount;
  }

  @override
  Future<void> init() async {}

  @override
  Future<List<String>> supportedCurrencies() async => currencies;
}
