import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:renqing_app/models/gift.dart';
import 'package:renqing_app/providers/repository_provider.dart';

final statisticsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repo = ref.watch(giftRepositoryProvider);

  final gifts = await repo.getAll();
  final yearly = await repo.getYearlyTotals();
  final byPerson = await repo.getTotalsByPerson();
  final occasionSplit = await repo.getTotalsByOccasionSplit();

  double totalSent = 0;
  double totalReceived = 0;

  for (final gift in gifts) {
    if (gift.direction == GiftDirection.sent) {
      totalSent += gift.amount;
    } else {
      totalReceived += gift.amount;
    }
  }

  return {
    'totalSent': totalSent,
    'totalReceived': totalReceived,
    'totalCount': gifts.length,
    'yearly': yearly,
    'byPerson': byPerson,
    'occasionSent': occasionSplit['sent']!,
    'occasionReceived': occasionSplit['received']!,
  };
});
