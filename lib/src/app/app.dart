import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/theme/app_theme.dart';
import '../data/models/category_presets.dart';
import '../data/repositories/repositories.dart';
import '../data/services/exchange_rate_service.dart';
import '../features/shell/view/shell_page.dart';

class ExpenseTrackerApp extends StatefulWidget {
  const ExpenseTrackerApp({
    super.key,
    this.expenseRepository,
    this.categoryRepository,
    this.currencyRepository,
    this.exchangeRateService,
  });

  final ExpenseRepository? expenseRepository;
  final CategoryRepository? categoryRepository;
  final CurrencyRepository? currencyRepository;
  final ExchangeRateService? exchangeRateService;

  @override
  State<ExpenseTrackerApp> createState() => _ExpenseTrackerAppState();
}

class _ExpenseTrackerAppState extends State<ExpenseTrackerApp> {
  ExchangeRateService? _exchangeRateService;
  late final ExpenseRepository _expenseRepository;
  late final CategoryRepository _categoryRepository;
  late final CurrencyRepository _currencyRepository;
  late final bool _shouldDisposeService;

  @override
  void initState() {
    super.initState();
    final providedCurrencyRepo = widget.currencyRepository;
    if (providedCurrencyRepo == null) {
      _exchangeRateService =
          widget.exchangeRateService ?? ExchangeRateService();
      _shouldDisposeService = widget.exchangeRateService == null;
      _currencyRepository = HiveCurrencyRepository(
        service: _exchangeRateService!,
      );
    } else {
      _exchangeRateService = widget.exchangeRateService;
      _shouldDisposeService = false;
      _currencyRepository = providedCurrencyRepo;
    }
    _expenseRepository = widget.expenseRepository ?? HiveExpenseRepository();
    _categoryRepository = widget.categoryRepository ?? HiveCategoryRepository();
    unawaited(_categoryRepository.ensureDefaults(defaultCategories()));
  }

  @override
  void dispose() {
    if (_shouldDisposeService && _exchangeRateService != null) {
      _exchangeRateService!.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ExpenseRepository>.value(value: _expenseRepository),
        RepositoryProvider<CategoryRepository>.value(
          value: _categoryRepository,
        ),
        RepositoryProvider<CurrencyRepository>.value(
          value: _currencyRepository,
        ),
      ],
      child: MaterialApp(
        title: 'Expense Tracker Lite',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const ShellPage(),
      ),
    );
  }
}
