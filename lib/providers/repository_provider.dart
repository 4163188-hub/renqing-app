import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:renqing_app/repositories/gift_repository.dart';
import 'package:renqing_app/providers/database_provider.dart';

final giftRepositoryProvider = Provider<GiftRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return GiftRepository(db);
});
