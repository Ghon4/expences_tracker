import 'dart:async';

import 'package:hive/hive.dart';

import '../data_sources/hive_box_names.dart';
import '../models/models.dart';

abstract class CategoryRepository {
  Future<void> init();
  Future<List<Category>> all();
  Stream<List<Category>> watchAll();
  Future<void> upsert(Category category);
  Future<void> delete(String id);
  Future<void> ensureDefaults(List<Category> defaults);
}

class HiveCategoryRepository implements CategoryRepository {
  HiveCategoryRepository({Future<Box<Category>> Function()? openBox})
    : _openBox =
          openBox ?? (() => Hive.openBox<Category>(HiveBoxNames.categories));

  final Future<Box<Category>> Function() _openBox;
  Box<Category>? _box;

  Future<Box<Category>> _ensureBox() async {
    return _box ??= await _openBox();
  }

  @override
  Future<void> init() => _ensureBox();

  @override
  Future<List<Category>> all() async {
    final box = await _ensureBox();
    return box.values.toList();
  }

  @override
  Stream<List<Category>> watchAll() async* {
    final box = await _ensureBox();
    yield box.values.toList();
    yield* box.watch().map((_) => box.values.toList());
  }

  @override
  Future<void> upsert(Category category) async {
    final box = await _ensureBox();
    await box.put(category.id, category);
  }

  @override
  Future<void> delete(String id) async {
    final box = await _ensureBox();
    await box.delete(id);
  }

  @override
  Future<void> ensureDefaults(List<Category> defaults) async {
    final box = await _ensureBox();
    if (box.isNotEmpty) return;
    await box.putAll({for (final item in defaults) item.id: item});
  }
}
