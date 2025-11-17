// ignore_for_file: must_be_immutable

import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

part 'filter_range.g.dart';

@HiveType(typeId: 3)
class FilterRange extends HiveObject with EquatableMixin {
  FilterRange({
    required this.id,
    required this.label,
    required this.start,
    required this.end,
    this.isCustom = false,
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String label;

  @HiveField(2)
  final DateTime start;

  @HiveField(3)
  final DateTime end;

  @HiveField(4)
  final bool isCustom;

  FilterRange copyWith({
    String? id,
    String? label,
    DateTime? start,
    DateTime? end,
    bool? isCustom,
  }) {
    return FilterRange(
      id: id ?? this.id,
      label: label ?? this.label,
      start: start ?? this.start,
      end: end ?? this.end,
      isCustom: isCustom ?? this.isCustom,
    );
  }

  @override
  List<Object?> get props => [id, label, start, end, isCustom];
}
