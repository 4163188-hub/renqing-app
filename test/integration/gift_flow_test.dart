import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:renqing_app/models/gift.dart';
import 'package:renqing_app/repositories/database_helper.dart';
import 'package:renqing_app/repositories/gift_repository.dart';
import 'package:renqing_app/providers/database_provider.dart';
import 'package:renqing_app/providers/repository_provider.dart';
import 'package:renqing_app/providers/gift_provider.dart';
import 'package:renqing_app/providers/statistics_provider.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('full CRUD flow: insert -> list -> edit -> delete', () async {
    final container = ProviderContainer(overrides: [
      databaseProvider.overrideWith((ref) => DatabaseHelper(inMemory: true)),
    ]);

    final repo = container.read(giftRepositoryProvider);

    // INSERT
    final id = await repo.insert(Gift(
      name: '王五',
      amount: 888.0,
      direction: GiftDirection.sent,
      occasion: '乔迁',
      date: DateTime(2026, 5, 15),
      note: '红包+鲜花',
    ));
    expect(id, greaterThan(0));

    // LIST
    var gifts = await repo.getAll();
    expect(gifts.length, 1);
    expect(gifts.first.name, '王五');

    // EDIT
    final existing = await repo.getById(id);
    final updated = existing!.copyWith(amount: 1000.0);
    await repo.update(updated);

    gifts = await repo.getAll();
    expect(gifts.first.amount, 1000.0);

    // DELETE
    await repo.delete(id);
    gifts = await repo.getAll();
    expect(gifts, isEmpty);
  });

  test('statistics flow: data -> aggregated results', () async {
    final container = ProviderContainer(overrides: [
      databaseProvider.overrideWith((ref) => DatabaseHelper(inMemory: true)),
    ]);

    final repo = container.read(giftRepositoryProvider);

    await repo.insert(Gift(name: 'A', amount: 100, direction: GiftDirection.sent, occasion: '婚礼', date: DateTime(2026, 1, 1)));
    await repo.insert(Gift(name: 'B', amount: 200, direction: GiftDirection.received, occasion: '婚礼', date: DateTime(2026, 2, 1)));
    await repo.insert(Gift(name: 'A', amount: 300, direction: GiftDirection.received, occasion: '生日', date: DateTime(2026, 3, 1)));

    final yearly = await repo.getYearlyTotals();
    expect(yearly.length, 1);
    expect(yearly.first['year'], 2026);
    expect((yearly.first['sent'] as num).toDouble(), 100.0);
    expect((yearly.first['received'] as num).toDouble(), 500.0);

    final byPerson = await repo.getTotalsByPerson();
    expect(byPerson.length, 2);

    final byOccasion = await repo.getTotalsByOccasion();
    expect(byOccasion.length, 2);
    final occasions = byOccasion.map((o) => o['occasion'] as String).toList();
    expect(occasions, containsAll(['婚礼', '生日']));

    container.dispose();
  });
}
