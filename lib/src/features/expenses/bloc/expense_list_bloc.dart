import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/models.dart';
import '../../../data/repositories/expense_repository.dart';
import '../../filters/filter_presets.dart';

part 'expense_list_event.dart';
part 'expense_list_state.dart';

class ExpenseListBloc extends Bloc<ExpenseListEvent, ExpenseListState> {
  ExpenseListBloc({required ExpenseRepository expenseRepository})
    : _expenseRepository = expenseRepository,
      super(ExpenseListState(filter: FilterPresets.thisMonth())) {
    on<ExpenseListFilterChanged>(_onFilterChanged);
    on<ExpenseListLoadMoreRequested>(_onLoadMoreRequested);
    on<ExpenseListRefreshed>(_onRefreshed);
  }

  final ExpenseRepository _expenseRepository;

  Future<void> _onFilterChanged(
    ExpenseListFilterChanged event,
    Emitter<ExpenseListState> emit,
  ) async {
    emit(
      ExpenseListState(filter: event.filter, status: ExpenseListStatus.loading),
    );
    await _fetchPage(emit, filter: event.filter, reset: true);
  }

  Future<void> _onLoadMoreRequested(
    ExpenseListLoadMoreRequested event,
    Emitter<ExpenseListState> emit,
  ) async {
    if (state.hasReachedEnd || state.status == ExpenseListStatus.loadingMore) {
      return;
    }
    emit(state.copyWith(status: ExpenseListStatus.loadingMore));
    await _fetchPage(emit, filter: state.filter, reset: false);
  }

  Future<void> _onRefreshed(
    ExpenseListRefreshed event,
    Emitter<ExpenseListState> emit,
  ) async {
    emit(state.copyWith(status: ExpenseListStatus.refreshing));
    await _fetchPage(emit, filter: state.filter, reset: true);
  }

  Future<void> _fetchPage(
    Emitter<ExpenseListState> emit, {
    required FilterRange filter,
    required bool reset,
  }) async {
    try {
      final nextPage = reset ? 0 : state.page + 1;
      final expenses = await _expenseRepository.fetch(
        page: nextPage,
        pageSize: ExpenseListState.pageSize,
        filter: filter,
      );

      final items = reset ? expenses : [...state.expenses, ...expenses];
      emit(
        state.copyWith(
          expenses: items,
          page: nextPage,
          hasReachedEnd: expenses.length < ExpenseListState.pageSize,
          status: ExpenseListStatus.success,
          filter: filter,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: ExpenseListStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }
}
