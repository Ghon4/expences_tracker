// ignore_for_file: must_be_immutable

import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

part 'category.g.dart';

@HiveType(typeId: 1)
class Category extends HiveObject with EquatableMixin {
  Category({
    required this.id,
    required this.name,
    required this.iconName,
    this.isCustom = false,
    this.colorHex,
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  /// Friendly identifier that maps to an icon asset or Material icon name.
  @HiveField(2)
  final String iconName;

  @HiveField(3)
  final bool isCustom;

  @HiveField(4)
  final int? colorHex;

  Category copyWith({
    String? id,
    String? name,
    String? iconName,
    bool? isCustom,
    int? colorHex,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      iconName: iconName ?? this.iconName,
      isCustom: isCustom ?? this.isCustom,
      colorHex: colorHex ?? this.colorHex,
    );
  }

  @override
  List<Object?> get props => [id, name, iconName, isCustom, colorHex];
}
