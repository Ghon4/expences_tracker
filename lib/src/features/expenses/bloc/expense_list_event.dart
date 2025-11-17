part of 'expense_list_bloc.dart';

sealed class ExpenseListEvent extends Equatable {
  const ExpenseListEvent();

  @override
  List<Object?> get props => [];
}

class ExpenseListFilterChanged extends ExpenseListEvent {
  const ExpenseListFilterChanged(this.filter);

  final FilterRange filter;

  @override
  List<Object?> get props => [filter];
}

class ExpenseListLoadMoreRequested extends ExpenseListEvent {
  const ExpenseListLoadMoreRequested();
}

class ExpenseListRefreshed extends ExpenseListEvent {
  const ExpenseListRefreshed();
}
