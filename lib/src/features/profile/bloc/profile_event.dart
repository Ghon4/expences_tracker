part of 'profile_bloc.dart';

sealed class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

class ProfileInitialized extends ProfileEvent {
  const ProfileInitialized();
}

class ProfileExportRequested extends ProfileEvent {
  const ProfileExportRequested(this.format, {this.dateRange});

  final ExportFormat format;
  final FilterRange? dateRange;

  @override
  List<Object?> get props => [format, dateRange];
}

class _ProfileExpensesChanged extends ProfileEvent {
  const _ProfileExpensesChanged(this.expenses);

  final List<Expense> expenses;

  @override
  List<Object?> get props => [expenses];
}

class _ProfileCategoriesChanged extends ProfileEvent {
  const _ProfileCategoriesChanged(this.categories);

  final List<Category> categories;

  @override
  List<Object?> get props => [categories];
}
