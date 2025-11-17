import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/models.dart';
import '../../../data/repositories/repositories.dart';
import '../../filters/filter_presets.dart';

part 'dashboard_event.dart';
part 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc({
    required ExpenseRepository expenseRepository,
    required CategoryRepository categoryRepository,
  }) : _expenseRepository = expenseRepository,
       _categoryRepository = categoryRepository,
       super(DashboardState(filter: FilterPresets.thisMonth())) {
    on<DashboardSubscriptionRequested>(_onSubscriptionRequested);
    on<DashboardFilterChanged>(_onFilterChanged);
    on<_DashboardExpensesChanged>(_onExpensesChanged);
    on<_DashboardCategoriesChanged>(_onCategoriesChanged);
  }

  final ExpenseRepository _expenseRepository;
  final CategoryRepository _categoryRepository;

  StreamSubscription<List<Expense>>? _expenseSubscription;
  StreamSubscription<List<Category>>? _categorySubscription;

  Future<void> _onSubscriptionRequested(
    DashboardSubscriptionRequested event,
    Emitter<DashboardState> emit,
  ) async {
    emit(state.copyWith(status: DashboardStatus.loading));

    await _expenseSubscription?.cancel();
    await _categorySubscription?.cancel();

    try {
      _expenseSubscription = _expenseRepository.watchAll().listen(
        (expenses) => add(_DashboardExpensesChanged(expenses)),
      );
      _categorySubscription = _categoryRepository.watchAll().listen(
        (categories) => add(_DashboardCategoriesChanged(categories)),
      );
    } catch (_) {
      emit(state.copyWith(status: DashboardStatus.failure));
    }
  }

  void _onExpensesChanged(
    _DashboardExpensesChanged event,
    Emitter<DashboardState> emit,
  ) {
    emit(
      state.copyWith(status: DashboardStatus.success, expenses: event.expenses),
    );
  }

  void _onCategoriesChanged(
    _DashboardCategoriesChanged event,
    Emitter<DashboardState> emit,
  ) {
    emit(
      state.copyWith(
        status: DashboardStatus.success,
        categories: event.categories,
      ),
    );
  }

  void _onFilterChanged(
    DashboardFilterChanged event,
    Emitter<DashboardState> emit,
  ) {
    emit(state.copyWith(filter: event.filter));
  }

  @override
  Future<void> close() async {
    await _expenseSubscription?.cancel();
    await _categorySubscription?.cancel();
    return super.close();
  }
}
