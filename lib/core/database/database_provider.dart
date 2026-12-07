import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';

/// Provides the single [AppDatabase] instance.
///
/// UI code must never import Drift types directly; it depends on
/// repositories that in turn depend on this provider. A restore closes the
/// database and invalidates this provider, so every repository reopens on
/// the restored file.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.closeOnce);
  return db;
});
