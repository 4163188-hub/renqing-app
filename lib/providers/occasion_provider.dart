import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:renqing_app/constants/occasions.dart';

class OccasionNotifier extends StateNotifier<List<String>> {
  OccasionNotifier() : super(List.from(defaultOccasions));

  void add(String occasion) {
    if (occasion.isNotEmpty && !state.contains(occasion)) {
      state = [...state, occasion];
    }
  }

  void remove(String occasion) {
    state = state.where((o) => o != occasion).toList();
  }

  void reset() {
    state = List.from(defaultOccasions);
  }
}

final occasionConfigProvider = StateNotifierProvider<OccasionNotifier, List<String>>((ref) {
  return OccasionNotifier();
});
