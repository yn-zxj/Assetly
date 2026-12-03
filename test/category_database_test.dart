import 'dart:convert';
import 'dart:io';

import 'package:assetly/src/data/app_database.dart';
import 'package:assetly/src/data/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory directory;
  late AppDatabase database;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('assetly-category-test');
    await databaseFactory.setDatabasesPath(directory.path);
    database = AppDatabase();
    await database.open();
  });
  tearDown(() async {
    if (database.db.isOpen) await database.db.close();
    await directory.delete(recursive: true);
  });

  test(
    'renames and removes all legacy aliases without removing assets',
    () async {
      final now = DateTime.now().toIso8601String();
      await database.importJson(
        jsonEncode({
          'categories': [
            {
              'id': 'legacy-medicine',
              'name': ' 药品保健　',
              'created_at': now,
              'updated_at': now,
            },
          ],
        }),
      );
      await database.saveItem({'name': '药盒', 'category_id': 'legacy-medicine'});
      await database.saveItem({'name': '药瓶', 'category_id': 'cat-medicine'});
      final category = (await database.getCategories()).singleWhere(
        (c) => c.name == '药品保健',
      );
      expect(category.count, 2);
      await database.saveCategory(
        CategoryKind.asset,
        ' 保健用品 ',
        id: category.id,
      );
      expect(
        (await database.getItems()).map((item) => item.categoryName),
        everyElement('保健用品'),
      );
      await expectLater(
        database.saveCategory(CategoryKind.asset, '保健用品'),
        throwsArgumentError,
      );
      await database.deleteCategory(CategoryKind.asset, category.id);
      final items = await database.getItems();
      expect(items.map((item) => item.name), unorderedEquals(['药盒', '药瓶']));
      expect(items.map((item) => item.categoryId), everyElement(isEmpty));
      expect(
        (await database.getCategories()).any((entry) => entry.name == '保健用品'),
        isFalse,
      );
    },
  );

  test(
    'upgrades existing medications and keeps doses and reminders after category deletion',
    () async {
      await database.saveMedicine(
        {'name': '眼药水'},
        {
          'medicine_type': 'ophthalmic',
          'expiry_date': '',
          'is_taking': 1,
          'time_slots': '08:30',
          'remaining_quantity': 15,
        },
      );
      final medicine = (await database.getMedicines()).single;
      await database.recordDose(medicine);
      await database.db.execute('DROP TABLE medicine_categories');
      await database.db.setVersion(9);
      await database.db.close();
      await database.open();

      final upgraded = (await database.getMedicines()).single;
      expect(upgraded.categoryName, '眼用');
      expect(
        (await database.getCategories(
          kind: CategoryKind.medicine,
        )).singleWhere((c) => c.id == 'ophthalmic').count,
        1,
      );
      await database.saveCategory(
        CategoryKind.medicine,
        '眼科',
        id: 'ophthalmic',
      );
      expect((await database.getMedicines()).single.categoryName, '眼科');
      await database.deleteCategory(CategoryKind.medicine, 'ophthalmic');
      await database.db.close();
      await database.open();
      final unclassified = (await database.getMedicines()).single;
      expect(unclassified.medicineType, isEmpty);
      expect(unclassified.categoryName, isEmpty);
      expect(unclassified.slots, ['08:30']);
      expect(unclassified.isTaking, isTrue);
      expect(await database.getTakenMedicineIdsToday(), {medicine.id});
      expect(
        (await database.getCategories(
          kind: CategoryKind.medicine,
        )).any((c) => c.id == 'ophthalmic'),
        isFalse,
      );
    },
  );

  test(
    'backs up custom categories and restores referenced legacy medicine types',
    () async {
      await database.saveCategory(CategoryKind.asset, '应急包');
      await database.saveCategory(CategoryKind.medicine, '旅行常备');
      final medicineCategory = (await database.getCategories(
        kind: CategoryKind.medicine,
      )).singleWhere((c) => c.name == '旅行常备');
      await database.saveMedicine(
        {'name': '测试药品'},
        {'medicine_type': medicineCategory.id, 'expiry_date': ''},
      );
      final backup = await database.exportJson();
      await database.deleteCategory(CategoryKind.medicine, medicineCategory.id);
      final (_, failures) = await database.importJson(backup);
      expect(failures, 0);
      expect((await database.getMedicines()).single.categoryName, '旅行常备');
      expect(
        (await database.getCategories()).any(
          (category) => category.name == '应急包',
        ),
        isTrue,
      );

      await database.deleteCategory(CategoryKind.medicine, 'internal');
      final legacy = jsonDecode(backup) as Map<String, dynamic>;
      legacy.remove('medicine_categories');
      (legacy['medicines'] as List).single['medicine_type'] = 'internal';
      final (_, legacyFailures) = await database.importJson(jsonEncode(legacy));
      expect(legacyFailures, 0);
      expect((await database.getMedicines()).single.categoryName, '内服');
    },
  );
}
