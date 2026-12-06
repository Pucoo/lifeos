// Helpers for migration tests: load hand-built SQL fixtures for old schema
// versions and describe a live SQLite schema so two databases can be
// compared (design.md section 10, tech.md "Database and Migrations").
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

/// Reads a SQL fixture and splits it into executable statements.
///
/// Line comments (`-- ...`) are removed. Fixtures must not contain `;`
/// inside string literals.
List<String> loadSqlFixture(String path) {
  final text = File(path).readAsStringSync();
  final withoutComments = text
      .split('\n')
      .map((line) {
        final index = line.indexOf('--');
        return index == -1 ? line : line.substring(0, index);
      })
      .join('\n');
  return withoutComments
      .split(';')
      .map((statement) => statement.trim())
      .where((statement) => statement.isNotEmpty)
      .toList();
}

/// An in-memory database that starts as the given fixture schema at
/// [userVersion], with [seed] statements applied, before Drift opens it.
///
/// Drift reads `PRAGMA user_version` after `setup` runs, so opening an
/// `AppDatabase` on this executor runs `onUpgrade` from [userVersion].
QueryExecutor fixtureDatabase({
  required String fixturePath,
  required int userVersion,
  List<String> seed = const [],
}) {
  final statements = loadSqlFixture(fixturePath);
  return NativeDatabase.memory(
    setup: (rawDb) {
      for (final statement in statements) {
        rawDb.execute(statement);
      }
      for (final statement in seed) {
        rawDb.execute(statement);
      }
      rawDb.execute('PRAGMA user_version = $userVersion');
    },
  );
}

String _normalizeSql(String? sql) =>
    (sql ?? '').replaceAll(RegExp(r'\s+'), ' ').trim();

/// A comparable description of every user table and index in [db].
///
/// Covers column definitions, primary keys, foreign keys, unique and
/// non-unique indexes (including SQLite auto-indexes for PRIMARY KEY and
/// UNIQUE), and the whitespace-normalized CREATE statements, which also
/// carry CHECK constraints.
Future<Map<String, Object?>> describeSchema(DatabaseConnectionUser db) async {
  Future<List<Map<String, Object?>>> rows(String sql) async =>
      (await db.customSelect(sql).get()).map((row) => row.data).toList();

  final tables = await rows(
    "SELECT name, sql FROM sqlite_master WHERE type = 'table' "
    "AND name NOT LIKE 'sqlite_%' ORDER BY name",
  );

  final description = <String, Object?>{};
  for (final table in tables) {
    final name = table['name']! as String;
    final indexes = <Map<String, Object?>>[];
    for (final index in await rows('PRAGMA index_list("$name")')) {
      final indexName = index['name']! as String;
      final columns = (await rows(
        'PRAGMA index_info("$indexName")',
      )).map((c) => c['name']).toList();
      indexes.add({
        // Auto-index names are numbered by SQLite; compare by content.
        'name': indexName.startsWith('sqlite_autoindex_') ? 'auto' : indexName,
        'unique': index['unique'],
        'origin': index['origin'],
        'partial': index['partial'],
        'columns': columns,
      });
    }
    indexes.sort((a, b) => '$a'.compareTo('$b'));

    description[name] = {
      'sql': _normalizeSql(table['sql'] as String?),
      'columns': await rows('PRAGMA table_info("$name")'),
      'foreignKeys': await rows('PRAGMA foreign_key_list("$name")'),
      'indexes': indexes,
    };
  }

  final namedIndexes = await rows(
    "SELECT name, tbl_name, sql FROM sqlite_master WHERE type = 'index' "
    "AND sql IS NOT NULL ORDER BY name",
  );
  description['__indexSql'] = [
    for (final index in namedIndexes)
      {
        'name': index['name'],
        'table': index['tbl_name'],
        'sql': _normalizeSql(index['sql'] as String?),
      },
  ];
  return description;
}
