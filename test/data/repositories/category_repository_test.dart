import 'dart:io';

import 'package:expences_tracker/src/data/models/category.dart';
import 'package:expences_tracker/src/data/repositories/category_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  late HiveCategoryRepository repository;
  late Directory tempDir;

  void registerAdapters() {
    final adapter = CategoryAdapter();
    if (!Hive.isAdapterRegistered(adapter.typeId)) {
      Hive.registerAdapter(adapter);
    }
  }

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('expences_tracker_test');
    Hive.init(tempDir.path);
    registerAdapters();
    repository = HiveCategoryRepository(
      openBox: () => Hive.openBox<Category>('categories_test'),
    );
    await repository.init();
  });

  tearDown(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  test('ensureDefaults seeds categories only when empty', () async {
    final defaults = [
      Category(id: 'a', name: 'A', iconName: 'groceries'),
      Category(id: 'b', name: 'B', iconName: 'rent'),
    ];
    await repository.ensureDefaults(defaults);
    var categories = await repository.all();
    expect(categories, hasLength(2));

    await repository.ensureDefaults([
      Category(id: 'c', name: 'C', iconName: 'shopping'),
    ]);
    categories = await repository.all();
    expect(categories, hasLength(2));
  });

  test('upsert updates existing category', () async {
    final category = Category(
      id: 'a',
      name: 'Groceries',
      iconName: 'groceries',
    );
    await repository.upsert(category);

    await repository.upsert(category.copyWith(name: 'Groceries Updated'));

    final categories = await repository.all();
    expect(categories.single.name, 'Groceries Updated');
  });
}
