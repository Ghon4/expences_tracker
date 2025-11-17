import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'data/models/category.dart';
import 'data/models/currency_rate.dart';
import 'data/models/expense.dart';
import 'data/models/filter_range.dart';

/// Prepares shared services (Hive, dependency injection, etc.) before
/// starting the widget tree.
Future<void> bootstrap(FutureOr<Widget> Function() builder) async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  _registerAdapters();

  final app = await builder();
  runApp(app);
}

void _registerAdapters() {
  if (!Hive.isAdapterRegistered(ExpenseAdapter().typeId)) {
    Hive.registerAdapter(ExpenseAdapter());
  }
  if (!Hive.isAdapterRegistered(ExpenseKindAdapter().typeId)) {
    Hive.registerAdapter(ExpenseKindAdapter());
  }
  if (!Hive.isAdapterRegistered(CategoryAdapter().typeId)) {
    Hive.registerAdapter(CategoryAdapter());
  }
  if (!Hive.isAdapterRegistered(CurrencyRateAdapter().typeId)) {
    Hive.registerAdapter(CurrencyRateAdapter());
  }
  if (!Hive.isAdapterRegistered(FilterRangeAdapter().typeId)) {
    Hive.registerAdapter(FilterRangeAdapter());
  }
}
