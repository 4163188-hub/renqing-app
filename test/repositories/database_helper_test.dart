import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:renqing_app/repositories/database_helper.dart';
import 'package:renqing_app/models/gift.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('DatabaseHelper', () {
    late DatabaseHelper dbHelper;

    setUp(() async {
      dbHelper = DatabaseHelper(inMemory: true);
      await dbHelper.database;
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('should create gifts table with correct schema', () async {
      final db = await dbHelper.database;

      final tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name='gifts'",
      );
      expect(tables, isNotEmpty);

      final columns = await db.rawQuery("PRAGMA table_info('gifts')");
      final columnNames = columns.map((c) => c['name'] as String).toList();

      expect(columnNames, containsAll([
        'id', 'name', 'amount', 'direction',
        'occasion', 'date', 'note', 'created_at', 'updated_at',
      ]));
    });

    test('should insert and retrieve a gift', () async {
      final db = await dbHelper.database;

      final gift = Gift(
        name: '测试',
        amount: 100.0,
        direction: GiftDirection.sent,
        occasion: '生日',
        date: DateTime(2026, 5, 1),
      );

      final id = await db.insert('gifts', gift.toMap());
      expect(id, 1);

      final rows = await db.query('gifts', where: 'id = ?', whereArgs: [id]);
      expect(rows.length, 1);
      expect(rows.first['name'], '测试');
    });
  });
}
