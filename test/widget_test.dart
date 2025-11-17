// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:expences_tracker/src/app/app.dart';
import 'package:expences_tracker/src/data/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/memory_repositories.dart';

void main() {
  testWidgets('renders dashboard shell', (tester) async {
    final now = DateTime.now();
    final expenseRepository = MemoryExpenseRepository(
      seed: [
        Expense(
          id: '1',
          categoryId: 'groceries',
          amount: 100,
          currencyCode: 'EGP',
          usdAmount: 3.2,
          date: DateTime(now.year, now.month, now.day, 12),
          notes: 'Weekly groceries',
          kind: ExpenseKind.expense,
        ),
      ],
    );
    final categoryRepository = MemoryCategoryRepository(
      seed: [
        Category(id: 'groceries', name: 'Groceries', iconName: 'groceries'),
      ],
    );
    final currencyRepository = MemoryCurrencyRepository();

    await tester.pumpWidget(
      ExpenseTrackerApp(
        expenseRepository: expenseRepository,
        categoryRepository: categoryRepository,
        currencyRepository: currencyRepository,
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.textContaining('Good Morning'), findsOneWidget);
    expect(find.text('Recent Expenses'), findsOneWidget);
    expect(find.textContaining('Groceries'), findsOneWidget);
  });
}
