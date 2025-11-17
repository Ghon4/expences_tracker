part of 'add_expense_bloc.dart';

sealed class AddExpenseEvent extends Equatable {
  const AddExpenseEvent();

  @override
  List<Object?> get props => [];
}

class AddExpenseInitialized extends AddExpenseEvent {
  const AddExpenseInitialized({this.date});

  final DateTime? date;

  @override
  List<Object?> get props => [date];
}

class _AddExpenseCategoriesUpdated extends AddExpenseEvent {
  const _AddExpenseCategoriesUpdated(this.categories);

  final List<Category> categories;

  @override
  List<Object?> get props => [categories];
}

class AddExpenseCategoryChanged extends AddExpenseEvent {
  const AddExpenseCategoryChanged(this.category);

  final Category category;

  @override
  List<Object?> get props => [category];
}

class AddExpenseAmountChanged extends AddExpenseEvent {
  const AddExpenseAmountChanged(this.amount);

  final double amount;

  @override
  List<Object?> get props => [amount];
}

class AddExpenseAmountTextChanged extends AddExpenseEvent {
  const AddExpenseAmountTextChanged(this.amountText);

  final String amountText;

  @override
  List<Object?> get props => [amountText];
}

class AddExpenseDateChanged extends AddExpenseEvent {
  const AddExpenseDateChanged(this.date);

  final DateTime date;

  @override
  List<Object?> get props => [date];
}

class AddExpenseNotesChanged extends AddExpenseEvent {
  const AddExpenseNotesChanged(this.notes);

  final String notes;

  @override
  List<Object?> get props => [notes];
}

class AddExpenseReceiptChanged extends AddExpenseEvent {
  const AddExpenseReceiptChanged(this.path);

  final String? path;

  @override
  List<Object?> get props => [path];
}

class AddExpenseKindChanged extends AddExpenseEvent {
  const AddExpenseKindChanged(this.kind);

  final ExpenseKind kind;

  @override
  List<Object?> get props => [kind];
}

class AddExpenseSubmitted extends AddExpenseEvent {
  const AddExpenseSubmitted();
}

class AddExpenseCurrencyChanged extends AddExpenseEvent {
  const AddExpenseCurrencyChanged(this.currencyCode);

  final String currencyCode;

  @override
  List<Object?> get props => [currencyCode];
}

class _AddExpenseCurrenciesLoaded extends AddExpenseEvent {
  const _AddExpenseCurrenciesLoaded(this.currencies);

  final List<String> currencies;

  @override
  List<Object?> get props => [currencies];
}
