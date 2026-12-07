import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/failures/failure.dart';
import 'package:lifeos/features/review/domain/usecases/daily_wrap_up.dart';

import 'fake_daily_review_repository.dart';

void main() {
  late FakeDailyReviewRepository repository;

  setUp(() => repository = FakeDailyReviewRepository());

  test('SaveDailyNote trims and stores empty notes as null', () async {
    final save = SaveDailyNote(
      repository,
      () => DateTime.utc(2026),
      () => 'n1',
    );
    await save(DateTime(2026, 3, 10, 22), '  Calm day.  ');
    expect(repository.notes['2026-03-10']!.note, 'Calm day.');
    await save(DateTime(2026, 3, 10), '   ');
    expect(repository.notes['2026-03-10']!.note, isNull);
  });

  test('SetDailyPriorities keeps the order of up to three tasks', () async {
    await SetDailyPriorities(repository)(DateTime(2026, 3, 11, 9), [
      'b',
      'a',
      'c',
    ]);
    expect(repository.priorities['2026-03-11'], ['b', 'a', 'c']);
  });

  test('SetDailyPriorities rejects more than three and duplicates', () async {
    final set = SetDailyPriorities(repository);
    await expectLater(
      set(DateTime(2026, 3, 11), ['a', 'b', 'c', 'd']),
      throwsA(isA<ValidationFailure>()),
    );
    await expectLater(
      set(DateTime(2026, 3, 11), ['a', 'a']),
      throwsA(isA<ValidationFailure>()),
    );
    expect(repository.priorities, isEmpty);
  });
}
