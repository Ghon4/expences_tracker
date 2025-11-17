// ignore_for_file: must_be_immutable

import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

part 'currency_rate.g.dart';

@HiveType(typeId: 2)
class CurrencyRate extends HiveObject with EquatableMixin {
  CurrencyRate({
    required this.base,
    required this.target,
    required this.rate,
    DateTime? fetchedAt,
  }) : fetchedAt = fetchedAt ?? DateTime.now();

  @HiveField(0)
  final String base;

  @HiveField(1)
  final String target;

  @HiveField(2)
  final double rate;

  @HiveField(3)
  final DateTime fetchedAt;

  @override
  List<Object?> get props => [base, target, rate, fetchedAt];
}
