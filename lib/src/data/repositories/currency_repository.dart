import 'dart:async';

import 'package:hive/hive.dart';

import '../data_sources/hive_box_names.dart';
import '../models/models.dart';
import '../services/exchange_rate_service.dart';

abstract class CurrencyRepository {
  Future<void> init();
  Future<double> convert({
    required double amount,
    required String from,
    required String to,
  });
  Future<List<String>> supportedCurrencies();
}

class HiveCurrencyRepository implements CurrencyRepository {
  HiveCurrencyRepository({
    required ExchangeRateService service,
    Future<Box<CurrencyRate>> Function()? openBox,
  }) : _service = service,
       _openBox =
           openBox ??
           (() => Hive.openBox<CurrencyRate>(HiveBoxNames.currencyRates));

  final ExchangeRateService _service;
  final Future<Box<CurrencyRate>> Function() _openBox;
  Box<CurrencyRate>? _box;

  Future<Box<CurrencyRate>> _ensureBox() async => _box ??= await _openBox();

  @override
  Future<void> init() => _ensureBox();

  @override
  Future<double> convert({
    required double amount,
    required String from,
    required String to,
  }) async {
    if (from.toUpperCase() == to.toUpperCase()) {
      return amount;
    }

    final rate = await _fetchAndPersistRate(from: from, to: to);
    return amount * rate;
  }

  Future<double> _fetchAndPersistRate({
    required String from,
    required String to,
  }) async {
    final rate = await _service.fetchRate(from: from, to: to);
    final box = await _ensureBox();
    final record = CurrencyRate(
      base: from.toUpperCase(),
      target: to.toUpperCase(),
      rate: rate,
    );
    await box.put('${record.base}_${record.target}', record);
    return rate;
  }

  @override
  Future<List<String>> supportedCurrencies() {
    return _service.fetchSupportedCurrencies();
  }
}
