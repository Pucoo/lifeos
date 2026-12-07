import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/schedule/domain/entities/schedule_entry.dart';
import 'package:lifeos/features/schedule/domain/entities/schedule_rules.dart';

final _created = DateTime.utc(2026, 1, 1);

ScheduleEntry _entry(
  String id, {
  String? title,
  ScheduleKind kind = ScheduleKind.recurring,
  int? weekday,
  DateTime? date,
  int start = 540,
  int end = 600,
  bool isActive = true,
}) => ScheduleEntry(
  id: id,
  title: title ?? 'Entry $id',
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
  // Tuesday 10 March 2026.
  final tuesday = DateTime(2026, 3, 10, 15);

  group('occursOn', () {
    test('a recurring entry occurs on its weekday every week', () {
      final entry = _entry('a', weekday: DateTime.tuesday);
      expect(entry.occursOn(tuesday), isTrue);
      expect(entry.occursOn(DateTime(2026, 3, 17)), isTrue);
      expect(entry.occursOn(DateTime(2026, 3, 11)), isFalse);
    });

    test('each weekday matches only its own day', () {
      final monday = DateTime(2026, 3, 9);
      for (var weekday = 1; weekday <= 7; weekday++) {
        final entry = _entry('a', weekday: weekday);
        for (var offset = 0; offset < 7; offset++) {
          final day = DateTime(2026, 3, 9 + offset);
          expect(
            entry.occursOn(day),
            day.weekday == weekday,
            reason: 'weekday $weekday on $day (monday $monday)',
          );
        }
      }
    });

    test('a one-time entry occurs only on its date', () {
      final entry = _entry(
        'a',
        kind: ScheduleKind.oneTime,
        date: DateTime(2026, 3, 10),
      );
      expect(entry.occursOn(tuesday), isTrue);
      expect(entry.occursOn(DateTime(2026, 3, 17)), isFalse);
      expect(entry.occursOn(DateTime(2026, 3, 9, 23, 59)), isFalse);
    });
  });

  group('compareScheduleEntries', () {
    test('orders by start, then end, then title, then id', () {
      final entries = [
        _entry('d', title: 'b', start: 600, end: 700),
        _entry('c', title: 'B', start: 540, end: 600),
        _entry('b', title: 'a', start: 540, end: 600),
        _entry('a', title: 'z', start: 540, end: 570),
        _entry('e', title: 'b', start: 600, end: 700),
      ]..sort(compareScheduleEntries);
      expect(entries.map((e) => e.id), ['a', 'b', 'c', 'd', 'e']);
    });

    test('is stable for identical entries apart from the id', () {
      final first = _entry('1');
      final second = _entry('2');
      expect(compareScheduleEntries(first, second), lessThan(0));
      expect(compareScheduleEntries(second, first), greaterThan(0));
      expect(compareScheduleEntries(first, first), 0);
    });
  });

  group('entriesForDay', () {
    test('mixes recurring and one-time entries in start order', () {
      final entries = [
        _entry('late', start: 900, end: 960),
        _entry(
          'once',
          kind: ScheduleKind.oneTime,
          date: DateTime(2026, 3, 10),
          start: 600,
          end: 660,
        ),
        _entry('early', start: 480, end: 540),
        _entry('other-day', weekday: DateTime.friday),
        _entry(
          'other-date',
          kind: ScheduleKind.oneTime,
          date: DateTime(2026, 3, 11),
        ),
      ];
      expect(entriesForDay(entries, tuesday).map((e) => e.id), [
        'early',
        'once',
        'late',
      ]);
    });

    test('skips inactive entries', () {
      final entries = [_entry('a'), _entry('b', isActive: false)];
      expect(entriesForDay(entries, tuesday).map((e) => e.id), ['a']);
    });

    test('returns an empty list when nothing matches', () {
      expect(entriesForDay([_entry('a', weekday: 5)], tuesday), isEmpty);
    });
  });
}
