import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:renqing_app/models/gift.dart';
import 'package:renqing_app/repositories/database_helper.dart';
import 'package:renqing_app/repositories/gift_repository.dart';
import 'package:renqing_app/services/export_service.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('exportToCsv should return valid CSV string', () async {
    final dbHelper = DatabaseHelper(inMemory: true);
    await dbHelper.database;
    final repo = GiftRepository(dbHelper);

    await repo.insert(Gift(name: '张三', amount: 500, direction: GiftDirection.sent, occasion: '婚礼', date: DateTime(2026, 5, 10), note: '红包'));
    await repo.insert(Gift(name: '李四', amount: 300, direction: GiftDirection.received, occasion: '生日', date: DateTime(2026, 3, 1)));

    final gifts = await repo.getAll();
    final csv = ExportService.toCsv(gifts);

    expect(csv, contains('姓名,金额,方向,事由,日期,备注'));
    expect(csv, contains('张三,500.0,送出,婚礼,2026-05-10,红包'));
    expect(csv, contains('李四,300.0,收到,生日,2026-03-01,'));
  });

  test('exportToJson should return valid JSON string', () async {
    final dbHelper = DatabaseHelper(inMemory: true);
    await dbHelper.database;
    final repo = GiftRepository(dbHelper);

    await repo.insert(Gift(name: '张三', amount: 500, direction: GiftDirection.sent, occasion: '婚礼', date: DateTime(2026, 5, 10)));

    final gifts = await repo.getAll();
    final json = ExportService.toJson(gifts);
    final decoded = jsonDecode(json) as List;

    expect(decoded.length, 1);
    expect(decoded[0]['name'], '张三');
    expect(decoded[0]['amount'], 500.0);
  });
}
