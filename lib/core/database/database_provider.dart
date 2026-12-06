import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';

/// Provides the single [AppDatabase] instance for the app's lifetime.
///
/// UI code must never import Drift types directly; it depends on
/// repositories (added in later phases) that in turn depend on this
/// provider.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
