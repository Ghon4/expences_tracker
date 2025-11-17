import 'dart:convert';

import 'package:http/http.dart' as http;

class ExchangeRateService {
  ExchangeRateService({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;
  static const _baseUrl = 'https://api.exchangerate-api.com/v4';

  Future<double> fetchRate({required String from, required String to}) async {
    final base = from.toUpperCase();
    final quote = to.toUpperCase();

    if (base == quote) {
      return 1;
    }

    // Fetch rates with the base currency
    final uri = Uri.parse('$_baseUrl/latest/$base');
    final response = await _client.get(uri);

    if (response.statusCode != 200) {
      throw ExchangeRateException(
        'Failed to fetch rate (${response.statusCode})',
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final rates = decoded['rates'];

    if (rates is Map<String, dynamic> && rates.containsKey(quote)) {
      final rate = rates[quote];
      if (rate is num) {
        return rate.toDouble();
      }
    }

    throw ExchangeRateException(
      'Currency $quote not found in exchange rates for base $base',
    );
  }

  void dispose() {
    _client.close();
  }

  Future<List<String>> fetchSupportedCurrencies() async {
    // Use USD as base to get a comprehensive list
    final uri = Uri.parse('$_baseUrl/latest/USD');
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw const ExchangeRateException('Failed to fetch currencies');
    }
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final rates = decoded['rates'];
    final base = decoded['base'];

    if (rates is Map<String, dynamic>) {
      final symbols = rates.keys.map((e) => e.toString().toUpperCase()).toSet();
      if (base is String) {
        symbols.add(base.toString().toUpperCase());
      }
      return symbols.toList()..sort();
    }
    throw const ExchangeRateException('Invalid currency response');
  }
}

class ExchangeRateException implements Exception {
  const ExchangeRateException(this.message);

  final String message;

  @override
  String toString() => 'ExchangeRateException: $message';
}
