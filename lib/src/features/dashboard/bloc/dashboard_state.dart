part of 'dashboard_bloc.dart';

enum DashboardStatus { initial, loading, success, failure }

class DashboardState extends Equatable {
  DashboardState({
    this.status = DashboardStatus.initial,
    this.expenses = const [],
    this.categories = const [],
    FilterRange? filter,
  }) : filter = filter ?? FilterPresets.thisMonth();

  final DashboardStatus status;
  final List<Expense> expenses;
  final List<Category> categories;
  final FilterRange filter;

  List<Expense> get filteredExpenses {
    final sorted = List<Expense>.from(expenses)
      ..sort((a, b) => b.date.compareTo(a.date));
    return sorted
        .where(
          (expense) =>
              !expense.date.isBefore(filter.start) &&
              !expense.date.isAfter(filter.end),
        )
        .toList();
  }

  List<Expense> get recentExpenses => filteredExpenses.take(5).toList();

  double get totalIncome => filteredExpenses
      .where((expense) => expense.kind == ExpenseKind.income)
      .fold<double>(0, (sum, expense) => sum + expense.usdAmount);

  double get totalExpenses => filteredExpenses
      .where((expense) => expense.kind == ExpenseKind.expense)
      .fold<double>(0, (sum, expense) => sum + expense.usdAmount);

  double get totalBalance => totalIncome - totalExpenses;

  DashboardState copyWith({
    DashboardStatus? status,
    List<Expense>? expenses,
    List<Category>? categories,
    FilterRange? filter,
  }) {
    return DashboardState(
      status: status ?? this.status,
      expenses: expenses ?? this.expenses,
      categories: categories ?? this.categories,
      filter: filter ?? this.filter,
    );
  }

  @override
  List<Object?> get props => [status, expenses, categories, filter];
}
