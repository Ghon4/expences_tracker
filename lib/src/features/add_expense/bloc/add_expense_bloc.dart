import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../data/models/models.dart';
import '../../../data/repositories/repositories.dart';

part 'add_expense_event.dart';
part 'add_expense_state.dart';

class AddExpenseBloc extends Bloc<AddExpenseEvent, AddExpenseState> {
  AddExpenseBloc({
    required ExpenseRepository expenseRepository,
    required CurrencyRepository currencyRepository,
    required CategoryRepository categoryRepository,
  }) : _expenseRepository = expenseRepository,
       _currencyRepository = currencyRepository,
       _categoryRepository = categoryRepository,
       super(AddExpenseState()) {
    on<AddExpenseInitialized>(_onInitialized);
    on<AddExpenseCategoryChanged>(_onCategoryChanged);
    on<AddExpenseAmountChanged>(_onAmountChanged);
    on<AddExpenseAmountTextChanged>(_onAmountTextChanged);
    on<AddExpenseDateChanged>(_onDateChanged);
    on<AddExpenseNotesChanged>(_onNotesChanged);
    on<AddExpenseReceiptChanged>(_onReceiptChanged);
    on<AddExpenseKindChanged>(_onKindChanged);
    on<AddExpenseSubmitted>(_onSubmitted);
    on<_AddExpenseCategoriesUpdated>(_onCategoriesUpdated);
    on<AddExpenseCurrencyChanged>(_onCurrencyChanged);
    on<_AddExpenseCurrenciesLoaded>(_onCurrenciesLoaded);

    _categorySubscription = _categoryRepository.watchAll().listen(
      (categories) => add(_AddExpenseCategoriesUpdated(categories)),
    );
  }

  final ExpenseRepository _expenseRepository;
  final CurrencyRepository _currencyRepository;
  final CategoryRepository _categoryRepository;
  StreamSubscription<List<Category>>? _categorySubscription;

  Future<void> _onInitialized(
    AddExpenseInitialized event,
    Emitter<AddExpenseState> emit,
  ) async {
    emit(state.copyWith(date: event.date ?? state.date));

    try {
      final currencies = await _currencyRepository.supportedCurrencies();
      if (currencies.isNotEmpty) {
        add(_AddExpenseCurrenciesLoaded(currencies));
      } else {
        // Fallback to common currencies if API fails
        add(
          const _AddExpenseCurrenciesLoaded([
            'USD',
            'EUR',
            'GBP',
            'JPY',
            'CAD',
            'AUD',
            'CHF',
            'CNY',
            'INR',
            'EGP',
          ]),
        );
      }
    } catch (error) {
      // Fallback to default currencies on error
      add(
        const _AddExpenseCurrenciesLoaded([
          'USD',
          'EUR',
          'GBP',
          'JPY',
          'CAD',
          'AUD',
          'CHF',
          'CNY',
          'INR',
          'EGP',
        ]),
      );
    }
  }

  void _onCategoriesUpdated(
    _AddExpenseCategoriesUpdated event,
    Emitter<AddExpenseState> emit,
  ) {
    final currentCategory = state.category;
    final newCategory =
        currentCategory ??
        (event.categories.isNotEmpty ? event.categories.first : null);

    // Validate category is still available
    if (newCategory != null &&
        !event.categories.any((c) => c.id == newCategory.id)) {
      emit(
        state.copyWith(
          categories: event.categories,
          category: event.categories.isNotEmpty ? event.categories.first : null,
          categoryError: event.categories.isEmpty
              ? 'Please add at least one category'
              : null,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        categories: event.categories,
        category: newCategory,
        categoryError: event.categories.isEmpty
            ? 'Please add at least one category'
            : null,
      ),
    );
  }

  void _onCategoryChanged(
    AddExpenseCategoryChanged event,
    Emitter<AddExpenseState> emit,
  ) {
    emit(state.copyWith(category: event.category, clearCategoryError: true));
  }

  void _onAmountChanged(
    AddExpenseAmountChanged event,
    Emitter<AddExpenseState> emit,
  ) {
    emit(state.copyWith(amount: event.amount));
  }

  void _onAmountTextChanged(
    AddExpenseAmountTextChanged event,
    Emitter<AddExpenseState> emit,
  ) {
    final amountText = event.amountText.trim();

    // Allow empty text while typing
    if (amountText.isEmpty) {
      emit(state.copyWith(amountText: '', amount: 0, clearAmountError: true));
      return;
    }

    // Parse the amount
    final amount = double.tryParse(amountText);

    if (amount == null) {
      emit(
        state.copyWith(
          amountText: amountText,
          amount: 0,
          amountError: 'Please enter a valid number',
        ),
      );
      return;
    }

    if (amount <= 0) {
      emit(
        state.copyWith(
          amountText: amountText,
          amount: amount,
          amountError: 'Amount must be greater than 0',
        ),
      );
      return;
    }

    if (amount > 999999999) {
      emit(
        state.copyWith(
          amountText: amountText,
          amount: amount,
          amountError: 'Amount is too large',
        ),
      );
      return;
    }

    // Valid amount
    emit(
      state.copyWith(
        amountText: amountText,
        amount: amount,
        clearAmountError: true,
      ),
    );
  }

  void _onDateChanged(
    AddExpenseDateChanged event,
    Emitter<AddExpenseState> emit,
  ) {
    final now = DateTime.now();
    final selectedDate = event.date;

    // Validate date is not in the future
    if (selectedDate.isAfter(now)) {
      emit(
        state.copyWith(
          date: selectedDate,
          dateError: 'Date cannot be in the future',
        ),
      );
      return;
    }

    // Validate date is not too far in the past (optional, but reasonable limit)
    final minDate = DateTime(1900);
    if (selectedDate.isBefore(minDate)) {
      emit(
        state.copyWith(
          date: selectedDate,
          dateError: 'Date is too far in the past',
        ),
      );
      return;
    }

    emit(state.copyWith(date: selectedDate, clearDateError: true));
  }

  void _onNotesChanged(
    AddExpenseNotesChanged event,
    Emitter<AddExpenseState> emit,
  ) {
    emit(state.copyWith(notes: event.notes));
  }

  void _onReceiptChanged(
    AddExpenseReceiptChanged event,
    Emitter<AddExpenseState> emit,
  ) {
    emit(state.copyWith(receiptPath: event.path));
  }

  void _onKindChanged(
    AddExpenseKindChanged event,
    Emitter<AddExpenseState> emit,
  ) {
    emit(state.copyWith(kind: event.kind));
  }

  void _onCurrencyChanged(
    AddExpenseCurrencyChanged event,
    Emitter<AddExpenseState> emit,
  ) {
    emit(state.copyWith(currencyCode: event.currencyCode));
  }

  void _onCurrenciesLoaded(
    _AddExpenseCurrenciesLoaded event,
    Emitter<AddExpenseState> emit,
  ) {
    final currencies = event.currencies;
    // Ensure USD is in the list and set as default if current currency is not in list
    final updatedCurrencies = currencies.toSet()..add('USD');
    final sortedCurrencies = updatedCurrencies.toList()..sort();

    // If current currency is not in the loaded list, default to USD
    final currencyCode = sortedCurrencies.contains(state.currencyCode)
        ? state.currencyCode
        : 'USD';

    emit(
      state.copyWith(currencies: sortedCurrencies, currencyCode: currencyCode),
    );
  }

  Future<void> _onSubmitted(
    AddExpenseSubmitted event,
    Emitter<AddExpenseState> emit,
  ) async {
    // Validate all fields before submission
    String? categoryError;
    String? amountError;
    String? dateError;

    if (state.category == null) {
      categoryError = 'Please select a category';
    }

    if (state.amount <= 0) {
      amountError = state.amountText.isEmpty
          ? 'Please enter an amount'
          : 'Amount must be greater than 0';
    }

    final now = DateTime.now();
    if (state.date.isAfter(now)) {
      dateError = 'Date cannot be in the future';
    }

    if (categoryError != null || amountError != null || dateError != null) {
      emit(
        state.copyWith(
          categoryError: categoryError,
          amountError: amountError,
          dateError: dateError,
        ),
      );
      return;
    }

    if (state.status == AddExpenseStatus.submitting) {
      return;
    }

    emit(
      state.copyWith(status: AddExpenseStatus.submitting, errorMessage: null),
    );

    try {
      final usdAmount = await _currencyRepository.convert(
        amount: state.amount,
        from: state.currencyCode,
        to: 'USD',
      );

      final expense = Expense(
        id: const Uuid().v4(),
        categoryId: state.category!.id,
        amount: state.amount,
        currencyCode: state.currencyCode,
        usdAmount: usdAmount,
        date: state.date,
        notes: state.notes?.isEmpty == true ? null : state.notes,
        receiptPath: state.receiptPath,
        kind: state.kind,
      );

      await _expenseRepository.save(expense);
      emit(state.copyWith(status: AddExpenseStatus.success));
    } catch (error) {
      // Provide user-friendly error messages
      String errorMessage;
      if (error.toString().contains('ExchangeRateException')) {
        if (error.toString().contains('Failed to fetch rate')) {
          errorMessage =
              'Unable to fetch exchange rate. Please check your internet connection and try again.';
        } else if (error.toString().contains('not found')) {
          errorMessage =
              'Currency conversion not available. Please try a different currency.';
        } else {
          errorMessage = 'Currency conversion failed. Please try again.';
        }
      } else {
        errorMessage = 'Failed to save expense: ${error.toString()}';
      }

      emit(
        state.copyWith(
          status: AddExpenseStatus.failure,
          errorMessage: errorMessage,
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _categorySubscription?.cancel();
    return super.close();
  }
}
