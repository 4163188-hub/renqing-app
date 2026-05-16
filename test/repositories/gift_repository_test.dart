import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:renqing_app/repositories/database_helper.dart';
import 'package:renqing_app/repositories/gift_repository.dart';
import 'package:renqing_app/models/gift.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('GiftRepository', () {
    late GiftRepository repo;

    setUp(() async {
      final dbHelper = DatabaseHelper(inMemory: true);
      await dbHelper.database;
      repo = GiftRepository(dbHelper);
    });

    test('insert should store a gift with auto-generated id', () async {
      final gift = Gift(
        name: '张三',
        amount: 500.0,
        direction: GiftDirection.sent,
        occasion: '婚礼',
        date: DateTime(2026, 5, 10),
      );

      final id = await repo.insert(gift);
      expect(id, greaterThan(0));

      final result = await repo.getById(id);
      expect(result, isNotNull);
      expect(result!.name, '张三');
      expect(result.amount, 500.0);
    });

    test('getAll should return gifts ordered by date descending', () async {
      await repo.insert(Gift(name: 'A', amount: 100, direction: GiftDirection.sent, occasion: '生日', date: DateTime(2026, 1, 1)));
      await repo.insert(Gift(name: 'B', amount: 200, direction: GiftDirection.received, occasion: '婚礼', date: DateTime(2026, 6, 1)));

      final gifts = await repo.getAll();
      expect(gifts.length, 2);
      expect(gifts.first.name, 'B');
      expect(gifts.last.name, 'A');
    });

    test('getAll with direction filter', () async {
      await repo.insert(Gift(name: '送出的', amount: 100, direction: GiftDirection.sent, occasion: '生日', date: DateTime(2026, 1, 1)));
      await repo.insert(Gift(name: '收到的', amount: 200, direction: GiftDirection.received, occasion: '婚礼', date: DateTime(2026, 2, 1)));

      final sent = await repo.getAll(direction: GiftDirection.sent);
      expect(sent.length, 1);
      expect(sent.first.name, '送出的');

      final received = await repo.getAll(direction: GiftDirection.received);
      expect(received.length, 1);
      expect(received.first.name, '收到的');
    });

    test('search should filter by name', () async {
      await repo.insert(Gift(name: '张三丰', amount: 100, direction: GiftDirection.sent, occasion: '生日', date: DateTime(2026, 1, 1)));
      await repo.insert(Gift(name: '李四', amount: 200, direction: GiftDirection.sent, occasion: '生日', date: DateTime(2026, 2, 1)));

      final results = await repo.search('张');
      expect(results.length, 1);
      expect(results.first.name, '张三丰');
    });

    test('update should modify an existing gift', () async {
      final id = await repo.insert(Gift(name: '张三', amount: 100, direction: GiftDirection.sent, occasion: '生日', date: DateTime(2026, 1, 1)));

      final existing = await repo.getById(id);
      final updated = existing!.copyWith(amount: 200, note: '加钱了');

      await repo.update(updated);
      final result = await repo.getById(id);
      expect(result!.amount, 200);
      expect(result.note, '加钱了');
    });

    test('delete should remove a gift', () async {
      final id = await repo.insert(Gift(name: '张三', amount: 100, direction: GiftDirection.sent, occasion: '生日', date: DateTime(2026, 1, 1)));

      await repo.delete(id);
      final result = await repo.getById(id);
      expect(result, isNull);
    });

    test('getTotalByYear should return sent and received totals per year', () async {
      await repo.insert(Gift(name: 'A', amount: 500, direction: GiftDirection.sent, occasion: '婚礼', date: DateTime(2025, 6, 1)));
      await repo.insert(Gift(name: 'B', amount: 300, direction: GiftDirection.received, occasion: '生日', date: DateTime(2025, 8, 1)));
      await repo.insert(Gift(name: 'C', amount: 1000, direction: GiftDirection.sent, occasion: '过年', date: DateTime(2026, 2, 1)));

      final yearly = await repo.getYearlyTotals();
      expect(yearly.length, 2);

      final year2025 = yearly.firstWhere((y) => y['year'] == 2025);
      expect(year2025['sent'], 500);
      expect(year2025['received'], 300);

      final year2026 = yearly.firstWhere((y) => y['year'] == 2026);
      expect(year2026['sent'], 1000);
      expect(year2026['received'], 0);
    });

    test('getTotalByPerson should return net balance per person', () async {
      await repo.insert(Gift(name: '张三', amount: 500, direction: GiftDirection.sent, occasion: '婚礼', date: DateTime(2026, 5, 1)));
      await repo.insert(Gift(name: '张三', amount: 300, direction: GiftDirection.received, occasion: '生日', date: DateTime(2026, 3, 1)));
      await repo.insert(Gift(name: '李四', amount: 200, direction: GiftDirection.sent, occasion: '满月', date: DateTime(2026, 4, 1)));

      final byPerson = await repo.getTotalsByPerson();

      final zhangsan = byPerson.firstWhere((p) => p['name'] == '张三');
      expect(zhangsan['sent'], 500);
      expect(zhangsan['received'], 300);
      expect(zhangsan['net'], 200);

      final lisi = byPerson.firstWhere((p) => p['name'] == '李四');
      expect(lisi['sent'], 200);
      expect(lisi['received'], 0);
      expect(lisi['net'], 200);
    });

    test('getTotalByOccasion should return amount sum per occasion', () async {
      await repo.insert(Gift(name: 'A', amount: 500, direction: GiftDirection.sent, occasion: '婚礼', date: DateTime(2026, 5, 1)));
      await repo.insert(Gift(name: 'B', amount: 300, direction: GiftDirection.sent, occasion: '生日', date: DateTime(2026, 5, 2)));
      await repo.insert(Gift(name: 'C', amount: 700, direction: GiftDirection.sent, occasion: '婚礼', date: DateTime(2026, 5, 3)));

      final byOccasion = await repo.getTotalsByOccasion();

      final wedding = byOccasion.firstWhere((o) => o['occasion'] == '婚礼');
      expect(wedding['total'], 1200);
      expect(wedding['count'], 2);

      final birthday = byOccasion.firstWhere((o) => o['occasion'] == '生日');
      expect(birthday['total'], 300);
      expect(birthday['count'], 1);
    });
  });
}
