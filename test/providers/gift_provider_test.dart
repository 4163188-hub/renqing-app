import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:renqing_app/repositories/database_helper.dart';
import 'package:renqing_app/repositories/gift_repository.dart';
import 'package:renqing_app/models/gift.dart';
import 'package:renqing_app/providers/gift_provider.dart';
import 'package:renqing_app/providers/database_provider.dart';
import 'package:renqing_app/providers/repository_provider.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('giftListProvider should return all gifts and respond to filter changes', () async {
    final container = ProviderContainer(overrides: [
      databaseProvider.overrideWith((ref) => DatabaseHelper(inMemory: true)),
    ]);

    final repo = container.read(giftRepositoryProvider);
    await repo.insert(Gift(name: '张三', amount: 500, direction: GiftDirection.sent, occasion: '婚礼', date: DateTime(2026, 5, 10)));
    await repo.insert(Gift(name: '李四', amount: 300, direction: GiftDirection.received, occasion: '生日', date: DateTime(2026, 5, 8)));

    final all = await container.read(giftListProvider.future);
    expect(all.length, 2);

    container.read(giftFilterProvider.notifier).state = GiftDirection.sent;
    final sent = await container.read(giftListProvider.future);
    expect(sent.length, 1);
    expect(sent.first.name, '张三');

    container.read(giftFilterProvider.notifier).state = null;
    container.read(giftSearchProvider.notifier).state = '李';
    final searched = await container.read(giftListProvider.future);
    expect(searched.length, 1);
    expect(searched.first.name, '李四');

    container.dispose();
  });
}
