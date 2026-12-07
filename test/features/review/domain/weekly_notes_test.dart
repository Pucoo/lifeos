import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/review/domain/usecases/weekly_notes.dart';

import 'fake_review_repository.dart';

void main() {
  late FakeReviewRepository repository;
  late DateTime now;
  var nextId = 0;

  setUp(() {
    repository = FakeReviewRepository();
    now = DateTime(2026, 3, 13, 20);
    nextId = 0;
  });

  SaveWeeklyNotes save() =>
      SaveWeeklyNotes(repository, () => now, () => 'id-${++nextId}');

  test('saves trimmed notes for the Monday of the week', () async {
    final review = await save()(DateTime(2026, 3, 12, 8), '  Good week.  ');

    expect(review.weekStart, DateTime(2026, 3, 9));
    expect(review.notes, 'Good week.');
    expect(review.createdAt, now.toUtc());
    expect(repository.reviews['2026-03-09']!.notes, 'Good week.');
  });

  test('keeps inner line breaks', () async {
    final review = await save()(DateTime(2026, 3, 9), 'One\n\nTwo');
    expect(review.notes, 'One\n\nTwo');
  });

  test('empty, whitespace-only and null notes become null', () async {
    expect((await save()(DateTime(2026, 3, 9), '')).notes, isNull);
    expect((await save()(DateTime(2026, 3, 9), ' \n ')).notes, isNull);
    expect((await save()(DateTime(2026, 3, 9), null)).notes, isNull);
  });

  test('saving again updates the same week, no second review', () async {
    final first = await save()(DateTime(2026, 3, 9), 'First');
    now = DateTime(2026, 3, 14, 9);
    await save()(DateTime(2026, 3, 15), 'Second');

    expect(repository.reviews, hasLength(1));
    final stored = repository.reviews['2026-03-09']!;
    expect(stored.id, first.id);
    expect(stored.notes, 'Second');
    expect(stored.createdAt, first.createdAt);
    expect(stored.updatedAt, now.toUtc());
  });

  test('different weeks have separate reviews', () async {
    await save()(DateTime(2026, 3, 9), 'A');
    await save()(DateTime(2026, 3, 16), 'B');
    expect(repository.reviews.keys, ['2026-03-09', '2026-03-16']);
  });

  test('WatchWeeklyReview reads the review of any day in the week', () async {
    await save()(DateTime(2026, 3, 9), 'Notes');
    final review = await WatchWeeklyReview(repository)(
      DateTime(2026, 3, 14),
    ).first;
    expect(review!.notes, 'Notes');
    expect(
      await WatchWeeklyReview(repository)(DateTime(2026, 3, 16)).first,
      isNull,
    );
  });
}
