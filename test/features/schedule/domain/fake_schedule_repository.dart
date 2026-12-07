import 'dart:async';

import 'package:lifeos/core/failures/failure.dart';
import 'package:lifeos/core/time/local_day.dart';
import 'package:lifeos/features/schedule/domain/entities/schedule_entry.dart';
import 'package:lifeos/features/schedule/domain/entities/schedule_rules.dart';
import 'package:lifeos/features/schedule/domain/repositories/schedule_repository.dart';

/// In-memory [ScheduleRepository] for use case and widget tests. Follows
/// the contract: content updates never touch `isActive`.
class FakeScheduleRepository implements ScheduleRepository {
  final Map<String, ScheduleEntry> entries = {};
  final _changes = StreamController<void>.broadcast();

  void seed(ScheduleEntry entry) => entries[entry.id] = entry;

  List<ScheduleEntry> _sorted(Iterable<ScheduleEntry> source) =>
      source.toList()..sort(compareScheduleEntries);

  Stream<List<ScheduleEntry>> _watch(
    List<ScheduleEntry> Function() query,
  ) async* {
    yield query();
    await for (final _ in _changes.stream) {
      yield query();
    }
  }

  @override
  Stream<List<ScheduleEntry>> watchScheduleForDate(DateTime date) => _watch(
    () => _sorted(entries.values.where((e) => e.isActive && e.occursOn(date))),
  );

  @override
  Stream<List<ScheduleEntry>> watchWeeklySchedule(DateTime weekStart) {
    final first = localDateOnly(weekStart);
    final last = addLocalDays(first, 6);
    return _watch(
      () => _sorted(
        entries.values.where(
          (e) =>
              e.isActive &&
              (e.isRecurring ||
                  (!e.date!.isBefore(first) && !e.date!.isAfter(last))),
        ),
      ),
    );
  }

  @override
  Stream<List<ScheduleEntry>> watchActiveEntries() =>
      _watch(() => _sorted(entries.values.where((e) => e.isActive)));

  @override
  Future<ScheduleEntry> getEntry(String id) async {
    final entry = entries[id];
    if (entry == null) throw const NotFoundFailure('Event not found.');
    return entry;
  }

  @override
  Future<void> createEntry(ScheduleEntry entry) async {
    entries[entry.id] = entry;
    _changes.add(null);
  }

  @override
  Future<void> updateEntry(ScheduleEntry entry) async {
    final existing = await getEntry(entry.id);
    entries[entry.id] = ScheduleEntry(
      id: existing.id,
      title: entry.title,
      description: entry.description,
      kind: entry.kind,
      weekday: entry.weekday,
      date: entry.date,
      startMinuteOfDay: entry.startMinuteOfDay,
      endMinuteOfDay: entry.endMinuteOfDay,
      reminderOffsetMinutes: entry.reminderOffsetMinutes,
      isActive: existing.isActive,
      createdAt: existing.createdAt,
      updatedAt: entry.updatedAt,
    );
    _changes.add(null);
  }

  @override
  Future<void> deactivateEntry(String id, DateTime updatedAt) async {
    final existing = await getEntry(id);
    entries[id] = ScheduleEntry(
      id: existing.id,
      title: existing.title,
      description: existing.description,
      kind: existing.kind,
      weekday: existing.weekday,
      date: existing.date,
      startMinuteOfDay: existing.startMinuteOfDay,
      endMinuteOfDay: existing.endMinuteOfDay,
      reminderOffsetMinutes: existing.reminderOffsetMinutes,
      isActive: false,
      createdAt: existing.createdAt,
      updatedAt: updatedAt,
    );
    _changes.add(null);
  }
}
