import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:renqing_app/models/gift.dart';
import 'package:renqing_app/providers/repository_provider.dart';

final giftFilterProvider = StateProvider<GiftDirection?>((ref) => null);
final giftSearchProvider = StateProvider<String>((ref) => '');

final giftListProvider = FutureProvider<List<Gift>>((ref) async {
  final repo = ref.watch(giftRepositoryProvider);
  final direction = ref.watch(giftFilterProvider);
  final search = ref.watch(giftSearchProvider);

  return repo.getAll(
    direction: direction,
    searchName: search.isEmpty ? null : search,
  );
});
