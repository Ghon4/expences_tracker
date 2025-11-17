part of 'add_expense_bloc.dart';

enum AddExpenseStatus { initial, submitting, success, failure }

class AddExpenseState extends Equatable {
  AddExpenseState({
    this.status = AddExpenseStatus.initial,
    this.category,
    this.categories = const [],
    this.amount = 0,
    this.amountText = '',
    this.currencyCode = 'USD',
    DateTime? date,
    this.notes = '',
    this.receiptPath,
    this.errorMessage,
    this.kind = ExpenseKind.expense,
    this.currencies = const [],
    this.categoryError,
    this.amountError,
    this.dateError,
  }) : date = date ?? DateTime.now();

  final AddExpenseStatus status;
  final Category? category;
  final List<Category> categories;
  final double amount;
  final String amountText;
  final String currencyCode;
  final DateTime date;
  final String? notes;
  final String? receiptPath;
  final String? errorMessage;
  final ExpenseKind kind;
  final List<String> currencies;
  final String? categoryError;
  final String? amountError;
  final String? dateError;

  bool get isValid =>
      category != null &&
      amount > 0 &&
      categoryError == null &&
      amountError == null &&
      dateError == null;

  AddExpenseState copyWith({
    AddExpenseStatus? status,
    Category? category,
    List<Category>? categories,
    double? amount,
    String? amountText,
    String? currencyCode,
    DateTime? date,
    String? notes,
    String? receiptPath,
    String? errorMessage,
    ExpenseKind? kind,
    List<String>? currencies,
    String? categoryError,
    String? amountError,
    String? dateError,
    bool clearCategoryError = false,
    bool clearAmountError = false,
    bool clearDateError = false,
  }) {
    return AddExpenseState(
      status: status ?? this.status,
      category: category ?? this.category,
      categories: categories ?? this.categories,
      amount: amount ?? this.amount,
      amountText: amountText ?? this.amountText,
      currencyCode: currencyCode ?? this.currencyCode,
      date: date ?? this.date,
      notes: notes ?? this.notes,
      receiptPath: receiptPath ?? this.receiptPath,
      errorMessage: errorMessage,
      kind: kind ?? this.kind,
      currencies: currencies ?? this.currencies,
      categoryError: clearCategoryError
          ? null
          : (categoryError ?? this.categoryError),
      amountError: clearAmountError ? null : (amountError ?? this.amountError),
      dateError: clearDateError ? null : (dateError ?? this.dateError),
    );
  }

  @override
  List<Object?> get props => [
    status,
    category,
    categories,
    amount,
    amountText,
    currencyCode,
    date,
    notes,
    receiptPath,
    errorMessage,
    kind,
    currencies,
    categoryError,
    amountError,
    dateError,
  ];
}
