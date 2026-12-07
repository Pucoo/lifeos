import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/app_database.dart' as db;
import 'package:lifeos/core/failures/failure.dart';
import 'package:lifeos/features/review/data/datasources/review_local_datasource.dart';
import 'package:lifeos/features/review/data/models/review_mapper.dart';
import 'package:lifeos/features/review/data/repositories/review_repository_impl.dart';
import 'package:lifeos/features/review/domain/entities/weekly_review.dart';
import 'package:lifeos/features/review/domain/repositories/review_repository.dart';

WeeklyReview _review(
  String id,
  DateTime weekStart, {
  String? notes,
  DateTime? createdAt,
  DateTime? updatedAt,
}) => WeeklyReview(
  id: id,
  weekStart: weekStart,
  notes: notes,
  createdAt: createdAt ?? DateTime.utc(2026, 3, 13, 8),
  updatedAt: updatedAt ?? DateTime.utc(2026, 3, 13, 8),
);

void main() {
  late db.AppDatabase database;
  late ReviewRepository repository;

  setUp(() {
    database = db.AppDatabase(NativeDatabase.memory());
    repository = ReviewRepositoryImpl(ReviewLocalDataSource(database));
  });

  tearDown(() async {
    await database.close();
  });

  test('a week with no review is null', () async {
    expect(await repository.watchReview(DateTime(2026, 3, 9)).first, isNull);
  });

  test('round-trips a review as a local week date', () async {
    await repository.saveReview(
      _review('a', DateTime(2026, 3, 9), notes: 'Good week.'),
    );

    final loaded = await repository.watchReview(DateTime(2026, 3, 9)).first;

    expect(loaded!.id, 'a');
    expect(loaded.weekStart, DateTime(2026, 3, 9));
    expect(loaded.notes, 'Good week.');
    expect(loaded.createdAt, DateTime.utc(2026, 3, 13, 8));
    final row = await database.select(database.weeklyReviews).getSingle();
    expect(row.weekStartLocal, '2026-03-09');
  });

  test('null notes are stored as null', () async {
    await repository.saveReview(_review('a', DateTime(2026, 3, 9)));
    final row = await database.select(database.weeklyReviews).getSingle();
    expect(row.notes, isNull);
  });

  test('saving the same week updates it and keeps id and createdAt', () async {
    await repository.saveReview(
      _review('first', DateTime(2026, 3, 9), notes: 'One'),
    );
    await repository.saveReview(
      _review(
        'second',
        DateTime(2026, 3, 9),
        notes: 'Two',
        createdAt: DateTime.utc(2026, 3, 14),
        updatedAt: DateTime.utc(2026, 3, 14, 9),
      ),
    );

    final rows = await database.select(database.weeklyReviews).get();
    expect(rows, hasLength(1));
    expect(rows.single.id, 'first');
    expect(rows.single.notes, 'Two');
    expect(
      rows.single.createdAtUtcMs,
      DateTime.utc(2026, 3, 13, 8).millisecondsSinceEpoch,
    );
    expect(
      rows.single.updatedAtUtcMs,
      DateTime.utc(2026, 3, 14, 9).millisecondsSinceEpoch,
    );
  });

  test('clearing notes keeps the review with null notes', () async {
    await repository.saveReview(
      _review('a', DateTime(2026, 3, 9), notes: 'One'),
    );
    await repository.saveReview(_review('b', DateTime(2026, 3, 9)));

    final loaded = await repository.watchReview(DateTime(2026, 3, 9)).first;
    expect(loaded, isNotNull);
    expect(loaded!.notes, isNull);
  });

  test(
    'different weeks are separate and survive reopening the stream',
    () async {
      await repository.saveReview(
        _review('a', DateTime(2026, 3, 9), notes: 'A'),
      );
      await repository.saveReview(
        _review('b', DateTime(2026, 3, 16), notes: 'B'),
      );

      expect(
        (await repository.watchReview(DateTime(2026, 3, 9)).first)!.notes,
        'A',
      );
      expect(
        (await repository.watchReview(DateTime(2026, 3, 16)).first)!.notes,
        'B',
      );
      expect(await repository.watchReview(DateTime(2026, 3, 23)).first, isNull);
    },
  );

  test('emits again after a save', () async {
    final emissions = <String?>[];
    final subscription = repository
        .watchReview(DateTime(2026, 3, 9))
        .listen((review) => emissions.add(review?.notes));
    addTearDown(subscription.cancel);

    await pumpEventQueue();
    await repository.saveReview(
      _review('a', DateTime(2026, 3, 9), notes: 'One'),
    );
    await pumpEventQueue();

    expect(emissions.first, isNull);
    expect(emissions.last, 'One');
  });

  test('the mapper rejects a stored review with a bad week date', () {
    const row = db.WeeklyReview(
      id: 'bad',
      weekStartLocal: '2026-02-30',
      createdAtUtcMs: 1,
      updatedAtUtcMs: 1,
    );
    expect(() => ReviewMapper.fromRow(row), throwsA(isA<DatabaseFailure>()));
  });
}
