import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:renqing_app/repositories/database_helper.dart';

final databaseProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper();
});
