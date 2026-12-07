import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/app_database.dart' hide DailyNote;
import 'package:lifeos/core/failures/failure.dart';
import 'package:lifeos/features/review/data/datasources/daily_review_local_datasource.dart';
import 'package:lifeos/features/review/data/repositories/daily_review_repository_impl.dart';
import 'package:lifeos/features/review/domain/entities/daily_note.dart';

void main() {
  late AppDatabase db;
  late DailyReviewRepositoryImpl repository;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repository = DailyReviewRepositoryImpl(DailyReviewLocalDataSource(db));
    for (final id in ['a', 'b', 'c']) {
      await db
          .into(db.tasks)
          .insert(
            TasksCompanion.insert(
              id: id,
              title: id,
              createdAtUtcMs: 0,
              updatedAtUtcMs: 0,
            ),
          );
    }
  });

  tearDown(() => db.close());

  DailyNote note(String id, String? text, int ms) => DailyNote(
    id: id,
    date: DateTime(2026, 3, 10),
    note: text,
    createdAt: DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true),
  );

  test('one note per day: a second save updates the text', () async {
    await repository.saveNote(note('n1', 'First', 1));
    await repository.saveNote(note('n2', 'Second', 2));
    final saved = await repository.watchNote(DateTime(2026, 3, 10, 22)).first;
    expect(saved!.id, 'n1');
    expect(saved.note, 'Second');
    expect(saved.updatedAt.millisecondsSinceEpoch, 2);
    expect(await repository.watchNote(DateTime(2026, 3, 11)).first, isNull);
  });

  test('priorities are replaced as a whole and keep their order', () async {
    final day = DateTime(2026, 3, 11);
    await repository.setPriorities(day, ['b', 'a']);
    expect(await repository.watchPriorityTaskIds(day).first, ['b', 'a']);
    await repository.setPriorities(day, ['c']);
    expect(await repository.watchPriorityTaskIds(day).first, ['c']);
    await repository.setPriorities(day, []);
    expect(await repository.watchPriorityTaskIds(day).first, isEmpty);
  });

  test('a missing task fails and leaves the priorities unchanged', () async {
    final day = DateTime(2026, 3, 11);
    await repository.setPriorities(day, ['a']);
    await expectLater(
      repository.setPriorities(day, ['b', 'missing']),
      throwsA(isA<DatabaseFailure>()),
    );
    expect(await repository.watchPriorityTaskIds(day).first, ['a']);
  });
}
