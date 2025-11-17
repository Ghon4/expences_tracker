part of 'dashboard_bloc.dart';

sealed class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => [];
}

class DashboardSubscriptionRequested extends DashboardEvent {
  const DashboardSubscriptionRequested();
}

class DashboardFilterChanged extends DashboardEvent {
  const DashboardFilterChanged(this.filter);

  final FilterRange filter;

  @override
  List<Object?> get props => [filter];
}

class _DashboardExpensesChanged extends DashboardEvent {
  const _DashboardExpensesChanged(this.expenses);

  final List<Expense> expenses;

  @override
  List<Object?> get props => [expenses];
}

class _DashboardCategoriesChanged extends DashboardEvent {
  const _DashboardCategoriesChanged(this.categories);

  final List<Category> categories;

  @override
  List<Object?> get props => [categories];
}
