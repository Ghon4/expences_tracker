import 'package:expences_tracker/src/data/models/expense.dart';
import 'package:expences_tracker/src/data/models/filter_range.dart';
import 'package:expences_tracker/src/data/repositories/expense_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:hive_test/hive_test.dart';

void main() {
  late HiveExpenseRepository repository;

  void registerAdapters() {
    final expenseAdapter = ExpenseAdapter();
    final kindAdapter = ExpenseKindAdapter();
    if (!Hive.isAdapterRegistered(expenseAdapter.typeId)) {
      Hive.registerAdapter(expenseAdapter);
    }
    if (!Hive.isAdapterRegistered(kindAdapter.typeId)) {
      Hive.registerAdapter(kindAdapter);
    }
  }

  setUp(() async {
    await setUpTestHive();
    registerAdapters();
    repository = HiveExpenseRepository(
      openBox: () => Hive.openBox<Expense>('expenses_test'),
    );
    await repository.init();
  });

  tearDown(() async {
    await tearDownTestHive();
  });

  test('saves and fetches expenses with pagination', () async {
    for (var i = 0; i < 15; i++) {
      await repository.save(
        Expense(
          id: '$i',
          categoryId: 'groceries',
          amount: 100,
          currencyCode: 'EGP',
          usdAmount: 3,
          date: DateTime(2024, 1, i + 1),
          kind: ExpenseKind.expense,
        ),
      );
    }

    final firstPage = await repository.fetch(page: 0, pageSize: 10);
    final secondPage = await repository.fetch(page: 1, pageSize: 10);

    expect(firstPage, hasLength(10));
    expect(secondPage, hasLength(5));
  });

  test('filters expenses by date range', () async {
    final now = DateTime.now();
    await repository.save(
      Expense(
        id: 'in',
        categoryId: 'groceries',
        amount: 50,
        currencyCode: 'EGP',
        usdAmount: 2,
        date: now,
        kind: ExpenseKind.expense,
      ),
    );
    await repository.save(
      Expense(
        id: 'out',
        categoryId: 'rent',
        amount: 100,
        currencyCode: 'EGP',
        usdAmount: 3,
        date: now.subtract(const Duration(days: 40)),
        kind: ExpenseKind.expense,
      ),
    );

    final filter = FilterRange(
      id: 'this_month',
      label: 'This month',
      start: DateTime(now.year, now.month, 1),
      end: DateTime(now.year, now.month + 1, 1),
    );

    final filtered = await repository.fetch(filter: filter);
    expect(filtered, hasLength(1));
    expect(filtered.first.id, 'in');
  });
}
