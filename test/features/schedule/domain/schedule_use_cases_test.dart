import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/failures/failure.dart';
import 'package:lifeos/features/schedule/domain/entities/schedule_entry.dart';
import 'package:lifeos/features/schedule/domain/entities/schedule_input.dart';
import 'package:lifeos/features/schedule/domain/usecases/create_schedule_entry.dart';
import 'package:lifeos/features/schedule/domain/usecases/deactivate_schedule_entry.dart';
import 'package:lifeos/features/schedule/domain/usecases/read_schedule.dart';
import 'package:lifeos/features/schedule/domain/usecases/update_schedule_entry.dart';

import 'fake_schedule_repository.dart';

final _created = DateTime.utc(2026, 1, 1, 8);
final _throwsValidation = throwsA(isA<ValidationFailure>());
final _throwsNotFound = throwsA(isA<NotFoundFailure>());

ScheduleEntry _entry(
  String id, {
  ScheduleKind kind = ScheduleKind.recurring,
  int? weekday,
  DateTime? date,
  int start = 540,
  int end = 600,
  bool isActive = true,
}) => ScheduleEntry(
  id: id,
  title: 'Entry $id',
  kind: kind,
  weekday: kind == ScheduleKind.recurring ? (weekday ?? 2) : null,
  date: kind == ScheduleKind.oneTime ? (date ?? DateTime(2026, 3, 10)) : null,
  startMinuteOfDay: start,
  endMinuteOfDay: end,
  isActive: isActive,
  createdAt: _created,
  updatedAt: _created,
);

void main() {
  late FakeScheduleRepository repository;
  late DateTime now;
  DateTime clock() => now;

  setUp(() {
    repository = FakeScheduleRepository();
    now = DateTime.utc(2026, 3, 1, 10);
  });

  group('CreateScheduleEntry', () {
    test('stores a normalized active weekly event', () async {
      final create = CreateScheduleEntry(repository, clock, () => 'id-1');
      final entry = await create(
        const ScheduleInput(
          title: '  Standup ',
          description: ' ',
          kind: ScheduleKind.recurring,
          weekday: DateTime.monday,
          startMinuteOfDay: 540,
          endMinuteOfDay: 555,
        ),
      );

      expect(entry.id, 'id-1');
      expect(entry.title, 'Standup');
      expect(entry.description, isNull);
      expect(entry.isActive, isTrue);
      expect(entry.createdAt, now);
      expect(entry.updatedAt, now);
      expect(repository.entries['id-1'], same(entry));
    });

    test('stores a one-time event with only the date', () async {
      final create = CreateScheduleEntry(repository, clock, () => 'id-1');
      final entry = await create(
        ScheduleInput(
          title: 'Dentist',
          kind: ScheduleKind.oneTime,
          date: DateTime(2026, 3, 12, 16),
          startMinuteOfDay: 600,
          endMinuteOfDay: 660,
        ),
      );

      expect(entry.kind, ScheduleKind.oneTime);
      expect(entry.date, DateTime(2026, 3, 12));
      expect(entry.weekday, isNull);
    });

    test('rejects invalid input and stores nothing', () async {
      final create = CreateScheduleEntry(repository, clock, () => 'id-1');
      await expectLater(
        create(
          const ScheduleInput(
            title: 'Standup',
            kind: ScheduleKind.recurring,
            weekday: 1,
            startMinuteOfDay: 600,
            endMinuteOfDay: 600,
          ),
        ),
        _throwsValidation,
      );
      expect(repository.entries, isEmpty);
    });
  });

  group('UpdateScheduleEntry', () {
    test('changes content, keeps createdAt and sets updatedAt', () async {
      repository.seed(_entry('a'));
      now = DateTime.utc(2026, 3, 5, 12);

      final updated = await UpdateScheduleEntry(repository, clock)(
        'a',
        ScheduleInput(
          title: ' Review ',
          kind: ScheduleKind.oneTime,
          date: DateTime(2026, 3, 20, 8),
          startMinuteOfDay: 700,
          endMinuteOfDay: 760,
        ),
      );

      expect(updated.title, 'Review');
      expect(updated.kind, ScheduleKind.oneTime);
      expect(updated.weekday, isNull);
      expect(updated.date, DateTime(2026, 3, 20));
      expect(updated.createdAt, _created);
      expect(updated.updatedAt, now);
      expect(repository.entries['a']!.isActive, isTrue);
    });

    test('rejects invalid input and leaves the entry unchanged', () async {
      final original = _entry('a');
      repository.seed(original);

      await expectLater(
        UpdateScheduleEntry(repository, clock)(
          'a',
          const ScheduleInput(
            title: 'Review',
            kind: ScheduleKind.recurring,
            weekday: 3,
            startMinuteOfDay: 700,
            endMinuteOfDay: 600,
          ),
        ),
        _throwsValidation,
      );
      expect(repository.entries['a'], same(original));
    });

    test('rejects an inactive entry', () async {
      repository.seed(_entry('a', isActive: false));
      await expectLater(
        UpdateScheduleEntry(repository, clock)(
          'a',
          const ScheduleInput(
            title: 'Review',
            kind: ScheduleKind.recurring,
            weekday: 3,
            startMinuteOfDay: 500,
            endMinuteOfDay: 600,
          ),
        ),
        _throwsValidation,
      );
    });

    test('throws NotFoundFailure for an unknown id', () async {
      await expectLater(
        UpdateScheduleEntry(repository, clock)(
          'missing',
          const ScheduleInput(
            title: 'Review',
            kind: ScheduleKind.recurring,
            weekday: 3,
            startMinuteOfDay: 500,
            endMinuteOfDay: 600,
          ),
        ),
        _throwsNotFound,
      );
    });
  });

  group('DeactivateScheduleEntry', () {
    test('marks the entry inactive and keeps the data', () async {
      repository.seed(_entry('a'));
      now = DateTime.utc(2026, 3, 6, 9);

      await DeactivateScheduleEntry(repository, clock)('a');

      final stored = repository.entries['a']!;
      expect(stored.isActive, isFalse);
      expect(stored.title, 'Entry a');
      expect(stored.updatedAt, now);
    });

    test('throws NotFoundFailure for an unknown id', () async {
      await expectLater(
        DeactivateScheduleEntry(repository, clock)('missing'),
        _throwsNotFound,
      );
    });
  });

  group('reading', () {
    test('GetScheduleEntry returns the entry or NotFoundFailure', () async {
      repository.seed(_entry('a'));
      final get = GetScheduleEntry(repository);
      expect((await get('a')).id, 'a');
      await expectLater(get('missing'), _throwsNotFound);
    });

    test('WatchScheduleForDate lists that day in start order', () async {
      repository
        ..seed(_entry('late', start: 900, end: 960))
        ..seed(_entry('early', start: 480, end: 540))
        ..seed(_entry('other-day', weekday: DateTime.friday))
        ..seed(_entry('removed', isActive: false));

      final entries = await WatchScheduleForDate(repository)(
        DateTime(2026, 3, 10, 22),
      ).first;

      expect(entries.map((e) => e.id), ['early', 'late']);
    });

    test(
      'WatchWeeklySchedule includes the one-time entries of that week',
      () async {
        repository
          ..seed(_entry('weekly'))
          ..seed(
            _entry(
              'in-week',
              kind: ScheduleKind.oneTime,
              date: DateTime(2026, 3, 15),
            ),
          )
          ..seed(
            _entry(
              'next-week',
              kind: ScheduleKind.oneTime,
              date: DateTime(2026, 3, 16),
            ),
          )
          ..seed(
            _entry(
              'last-week',
              kind: ScheduleKind.oneTime,
              date: DateTime(2026, 3, 8),
            ),
          );

        // Wednesday of the week Monday 9 to Sunday 15 March 2026.
        final entries = await WatchWeeklySchedule(repository)(
          DateTime(2026, 3, 11),
        ).first;

        expect(entries.map((e) => e.id).toSet(), {'weekly', 'in-week'});
      },
    );
  });
}
