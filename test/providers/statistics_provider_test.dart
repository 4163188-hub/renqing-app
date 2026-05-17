import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:renqing_app/models/gift.dart';
import 'package:renqing_app/repositories/database_helper.dart';
import 'package:renqing_app/providers/statistics_provider.dart';
import 'package:renqing_app/providers/database_provider.dart';
import 'package:renqing_app/providers/repository_provider.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('statisticsProvider should compute correct stats', () async {
    final container = ProviderContainer(overrides: [
      databaseProvider.overrideWith((ref) => DatabaseHelper(inMemory: true)),
    ]);

    final repo = container.read(giftRepositoryProvider);
    await repo.insert(Gift(name: '张三', amount: 500, direction: GiftDirection.sent, occasion: '婚礼', date: DateTime(2025, 5, 1)));
    await repo.insert(Gift(name: '李四', amount: 300, direction: GiftDirection.received, occasion: '生日', date: DateTime(2026, 3, 1)));
    await repo.insert(Gift(name: '张三', amount: 200, direction: GiftDirection.received, occasion: '过年', date: DateTime(2026, 2, 1)));

    final stats = await container.read(statisticsProvider.future);

    expect(stats['totalSent'], 500.0);
    expect(stats['totalReceived'], 500.0);

    final yearly = stats['yearly'] as List<Map<String, dynamic>>;
    expect(yearly.length, 2);

    final byPerson = stats['byPerson'] as List<Map<String, dynamic>>;
    expect(byPerson.length, 2);

    final occasionSent = stats['occasionSent'] as Map<String, double>;
    final occasionReceived = stats['occasionReceived'] as Map<String, double>;
    expect(occasionSent.length + occasionReceived.length, 3);

    container.dispose();
  });
}
