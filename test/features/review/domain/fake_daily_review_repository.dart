import 'dart:async';

import 'package:lifeos/core/time/local_day.dart';
import 'package:lifeos/features/review/domain/entities/daily_note.dart';
import 'package:lifeos/features/review/domain/repositories/daily_review_repository.dart';

/// In-memory [DailyReviewRepository] for tests. Keys are `yyyy-MM-dd`.
class FakeDailyReviewRepository implements DailyReviewRepository {
  final Map<String, DailyNote> notes = {};
  final Map<String, List<String>> priorities = {};
  final _changes = StreamController<void>.broadcast();

  Stream<T> _watch<T>(T Function() query) async* {
    yield query();
    await for (final _ in _changes.stream) {
      yield query();
    }
  }

  @override
  Stream<DailyNote?> watchNote(DateTime date) =>
      _watch(() => notes[formatLocalDate(date)]);

  @override
  Future<void> saveNote(DailyNote note) async {
    final key = formatLocalDate(note.date);
    final existing = notes[key];
    notes[key] = existing == null
        ? note
        : DailyNote(
            id: existing.id,
            date: existing.date,
            note: note.note,
            createdAt: existing.createdAt,
            updatedAt: note.updatedAt,
          );
    _changes.add(null);
  }

  @override
  Stream<List<String>> watchPriorityTaskIds(DateTime date) =>
      _watch(() => [...?priorities[formatLocalDate(date)]]);

  @override
  Future<void> setPriorities(DateTime date, List<String> taskIds) async {
    priorities[formatLocalDate(date)] = [...taskIds];
    _changes.add(null);
  }
}
