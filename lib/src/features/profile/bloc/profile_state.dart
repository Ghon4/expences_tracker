part of 'profile_bloc.dart';

enum ProfileStatus {
  initial,
  loading,
  success,
  exporting,
  exportSuccess,
  exportFailure,
}

class ProfileState extends Equatable {
  ProfileState({
    this.status = ProfileStatus.initial,
    this.expenses = const [],
    this.categories = const [],
    this.exportFilePath,
    this.errorMessage,
  });

  final ProfileStatus status;
  final List<Expense> expenses;
  final List<Category> categories;
  final String? exportFilePath;
  final String? errorMessage;

  double get totalIncome => expenses
      .where((expense) => expense.kind == ExpenseKind.income)
      .fold<double>(0, (sum, expense) => sum + expense.usdAmount);

  double get totalExpenses => expenses
      .where((expense) => expense.kind == ExpenseKind.expense)
      .fold<double>(0, (sum, expense) => sum + expense.usdAmount);

  double get totalBalance => totalIncome - totalExpenses;

  int get expenseCount => expenses.length;

  int get categoryCount => categories.length;

  Map<String, dynamic> get stats => {
    'totalIncome': totalIncome,
    'totalExpenses': totalExpenses,
    'totalBalance': totalBalance,
    'expenseCount': expenseCount,
    'categoryCount': categoryCount,
  };

  ProfileState copyWith({
    ProfileStatus? status,
    List<Expense>? expenses,
    List<Category>? categories,
    String? exportFilePath,
    String? errorMessage,
    bool clearExportFilePath = false,
    bool clearErrorMessage = false,
  }) {
    return ProfileState(
      status: status ?? this.status,
      expenses: expenses ?? this.expenses,
      categories: categories ?? this.categories,
      exportFilePath: clearExportFilePath
          ? null
          : (exportFilePath ?? this.exportFilePath),
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    expenses,
    categories,
    exportFilePath,
    errorMessage,
  ];
}
