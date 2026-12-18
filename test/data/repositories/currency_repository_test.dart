import 'dart:io';

import 'package:expences_tracker/src/data/models/currency_rate.dart';
import 'package:expences_tracker/src/data/repositories/currency_repository.dart';
import 'package:expences_tracker/src/data/services/exchange_rate_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:mocktail/mocktail.dart';

class _MockExchangeRateService extends Mock implements ExchangeRateService {}

void main() {
  late HiveCurrencyRepository repository;
  late Directory tempDir;
  late _MockExchangeRateService service;

  void registerAdapters() {
    final adapter = CurrencyRateAdapter();
    if (!Hive.isAdapterRegistered(adapter.typeId)) {
      Hive.registerAdapter(adapter);
    }
  }

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('expences_tracker_test');
    Hive.init(tempDir.path);
    registerAdapters();
    service = _MockExchangeRateService();
    repository = HiveCurrencyRepository(
      service: service,
      openBox: () => Hive.openBox<CurrencyRate>('currency_rates_test'),
    );
    await repository.init();
  });

  tearDown(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  test('converts using fetched rate', () async {
    when(
      () => service.fetchRate(
        from: any(named: 'from'),
        to: any(named: 'to'),
      ),
    ).thenAnswer((_) async => 0.5);

    final result = await repository.convert(amount: 10, from: 'EGP', to: 'USD');
    expect(result, 5);
  });

  test(
    'returns same amount when currencies match without calling service',
    () async {
      final result = await repository.convert(
        amount: 25,
        from: 'USD',
        to: 'usd',
      );
      expect(result, 25);
      verifyNever(
        () => service.fetchRate(
          from: any(named: 'from'),
          to: any(named: 'to'),
        ),
      );
    },
  );

  test('returns supported currencies from service', () async {
    when(
      () => service.fetchSupportedCurrencies(),
    ).thenAnswer((_) async => ['USD', 'EUR']);

    final currencies = await repository.supportedCurrencies();
    expect(currencies, containsAll(['USD', 'EUR']));
  });
}
