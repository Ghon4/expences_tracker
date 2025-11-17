import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/models.dart';
import '../../../data/repositories/repositories.dart';
import '../../../data/services/export_service.dart';

part 'profile_event.dart';
part 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc({
    required ExpenseRepository expenseRepository,
    required CategoryRepository categoryRepository,
    ExportService? exportService,
  }) : _expenseRepository = expenseRepository,
       _categoryRepository = categoryRepository,
       _exportService = exportService ?? ExportService(),
       super(ProfileState()) {
    on<ProfileInitialized>(_onInitialized);
    on<ProfileExportRequested>(_onExportRequested);
    on<_ProfileExpensesChanged>(_onExpensesChanged);
    on<_ProfileCategoriesChanged>(_onCategoriesChanged);
  }

  final ExpenseRepository _expenseRepository;
  final CategoryRepository _categoryRepository;
  final ExportService _exportService;

  StreamSubscription<List<Expense>>? _expenseSubscription;
  StreamSubscription<List<Category>>? _categorySubscription;

  Future<void> _onInitialized(
    ProfileInitialized event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(status: ProfileStatus.loading));

    await _expenseSubscription?.cancel();
    await _categorySubscription?.cancel();

    try {
      _expenseSubscription = _expenseRepository.watchAll().listen(
        (expenses) => add(_ProfileExpensesChanged(expenses)),
      );
      _categorySubscription = _categoryRepository.watchAll().listen(
        (categories) => add(_ProfileCategoriesChanged(categories)),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: ProfileStatus.success,
          errorMessage: 'Failed to load profile data: ${error.toString()}',
        ),
      );
    }
  }

  void _onExpensesChanged(
    _ProfileExpensesChanged event,
    Emitter<ProfileState> emit,
  ) {
    emit(
      state.copyWith(
        status: ProfileStatus.success,
        expenses: event.expenses,
        clearErrorMessage: true,
      ),
    );
  }

  void _onCategoriesChanged(
    _ProfileCategoriesChanged event,
    Emitter<ProfileState> emit,
  ) {
    emit(
      state.copyWith(
        status: ProfileStatus.success,
        categories: event.categories,
        clearErrorMessage: true,
      ),
    );
  }

  Future<void> _onExportRequested(
    ProfileExportRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(
      state.copyWith(
        status: ProfileStatus.exporting,
        clearExportFilePath: true,
        clearErrorMessage: true,
      ),
    );

    try {
      List<Expense> expensesToExport = state.expenses;

      if (event.dateRange != null) {
        expensesToExport = expensesToExport
            .where(
              (expense) =>
                  !expense.date.isBefore(event.dateRange!.start) &&
                  !expense.date.isAfter(event.dateRange!.end),
            )
            .toList();
      }

      expensesToExport.sort((a, b) => b.date.compareTo(a.date));

      String filePath;
      if (event.format == ExportFormat.csv) {
        filePath = await _exportService.exportToCSV(
          expensesToExport,
          state.categories,
        );
      } else {
        final filteredTotalIncome = expensesToExport
            .where((expense) => expense.kind == ExpenseKind.income)
            .fold<double>(0, (sum, expense) => sum + expense.usdAmount);
        final filteredTotalExpenses = expensesToExport
            .where((expense) => expense.kind == ExpenseKind.expense)
            .fold<double>(0, (sum, expense) => sum + expense.usdAmount);

        final stats = {
          'totalIncome': filteredTotalIncome,
          'totalExpenses': filteredTotalExpenses,
          'totalBalance': filteredTotalIncome - filteredTotalExpenses,
          'expenseCount': expensesToExport.length,
          'categoryCount': state.categoryCount,
        };

        filePath = await _exportService.exportToPDF(
          expensesToExport,
          state.categories,
          stats,
        );
      }

      emit(
        state.copyWith(
          status: ProfileStatus.exportSuccess,
          exportFilePath: filePath,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: ProfileStatus.exportFailure,
          errorMessage: 'Export failed: ${error.toString()}',
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _expenseSubscription?.cancel();
    await _categorySubscription?.cancel();
    return super.close();
  }
}
