part of 'expense_list_bloc.dart';

enum ExpenseListStatus {
  initial,
  loading,
  success,
  loadingMore,
  refreshing,
  failure,
}

class ExpenseListState extends Equatable {
  ExpenseListState({
    this.status = ExpenseListStatus.initial,
    this.expenses = const [],
    this.page = -1,
    this.hasReachedEnd = false,
    this.errorMessage,
    FilterRange? filter,
  }) : filter = filter ?? FilterPresets.thisMonth();

  static const pageSize = 10;

  final ExpenseListStatus status;
  final List<Expense> expenses;
  final int page;
  final bool hasReachedEnd;
  final String? errorMessage;
  final FilterRange filter;

  ExpenseListState copyWith({
    ExpenseListStatus? status,
    List<Expense>? expenses,
    int? page,
    bool? hasReachedEnd,
    String? errorMessage,
    FilterRange? filter,
  }) {
    return ExpenseListState(
      status: status ?? this.status,
      expenses: expenses ?? this.expenses,
      page: page ?? this.page,
      hasReachedEnd: hasReachedEnd ?? this.hasReachedEnd,
      errorMessage: errorMessage,
      filter: filter ?? this.filter,
    );
  }

  @override
  List<Object?> get props => [
    status,
    expenses,
    page,
    hasReachedEnd,
    errorMessage,
    filter,
  ];
}
