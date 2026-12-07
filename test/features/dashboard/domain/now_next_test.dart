import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/dashboard/domain/entities/now_next.dart';
import 'package:lifeos/features/schedule/domain/entities/schedule_entry.dart';

ScheduleEntry _entry(String id, int start, int end) => ScheduleEntry(
  id: id,
  title: id,
  kind: ScheduleKind.recurring,
  weekday: 2,
  startMinuteOfDay: start,
  endMinuteOfDay: end,
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
);

DateTime _at(int hour, int minute) => DateTime(2026, 3, 10, hour, minute);

void main() {
  final entries = [
    _entry('work', 8 * 60, 12 * 60),
    _entry('lunch', 12 * 60, 13 * 60),
    _entry('free', 19 * 60, 22 * 60),
    _entry('coding', 19 * 60 + 30, 20 * 60 + 45),
  ];

  test('an entry running now wins', () {
    expect(
      findNowOrNext(entries, _at(9, 0)),
      NowNext(entries[0], NowNextKind.now),
    );
  });

  test('the end minute is not part of the entry', () {
    expect(
      findNowOrNext(entries, _at(12, 0)),
      NowNext(entries[1], NowNextKind.now),
    );
  });

  test('between entries the next one is shown', () {
    expect(
      findNowOrNext(entries, _at(15, 0)),
      NowNext(entries[2], NowNextKind.next),
    );
  });

  test('of overlapping entries the one that started last wins', () {
    expect(
      findNowOrNext(entries, _at(20, 0)),
      NowNext(entries[3], NowNextKind.now),
    );
  });

  test('nothing is returned after the last entry or for an empty day', () {
    expect(findNowOrNext(entries, _at(22, 30)), isNull);
    expect(findNowOrNext([], _at(9, 0)), isNull);
  });
}
