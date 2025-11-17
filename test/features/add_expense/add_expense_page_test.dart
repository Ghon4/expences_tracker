import 'package:expences_tracker/src/data/models/category.dart';
import 'package:expences_tracker/src/data/repositories/repositories.dart';
import 'package:expences_tracker/src/features/add_expense/view/add_expense_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../helpers/memory_repositories.dart';

void main() {
  testWidgets('enables save after selecting category and entering amount', (
    tester,
  ) async {
    final expenseRepository = MemoryExpenseRepository();
    final categoryRepository = MemoryCategoryRepository(
      seed: [
        Category(id: 'groceries', name: 'Groceries', iconName: 'groceries'),
      ],
    );
    final currencyRepository = MemoryCurrencyRepository(
      currencies: ['EGP', 'USD', 'EUR'],
    );

    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<ExpenseRepository>.value(value: expenseRepository),
          RepositoryProvider<CategoryRepository>.value(
            value: categoryRepository,
          ),
          RepositoryProvider<CurrencyRepository>.value(
            value: currencyRepository,
          ),
        ],
        child: const MaterialApp(home: AddExpensePage()),
      ),
    );

    await tester.pumpAndSettle();

    final textFields = find.byType(TextFormField);
    expect(textFields, findsWidgets);

    await tester.tap(textFields.first, warnIfMissed: false);
    await tester.pumpAndSettle();

    final categoryListTile = find.widgetWithText(ListTile, 'Groceries');
    expect(categoryListTile, findsOneWidget);
    await tester.tap(categoryListTile);
    await tester.pumpAndSettle();

    final amountField = find.byKey(const Key('amountField'));
    expect(amountField, findsOneWidget);

    await tester.enterText(amountField, '50');
    await tester.pumpAndSettle();

    final saveButton = find.widgetWithText(ElevatedButton, 'Save');
    final buttonWidget = tester.widget<ElevatedButton>(saveButton);
    expect(buttonWidget.onPressed, isNotNull);

    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Expense saved'), findsOneWidget);
  });
}
