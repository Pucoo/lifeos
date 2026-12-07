import '../../../../core/database/database_errors.dart';
import '../../../../core/time/local_day.dart';
import '../../domain/entities/weekly_review.dart';
import '../../domain/repositories/review_repository.dart';
import '../datasources/review_local_datasource.dart';
import '../models/review_mapper.dart';

/// Drift-backed [ReviewRepository]. Converts known database errors to
/// `Failure`s and lets unknown errors through unchanged (design.md 9).
class ReviewRepositoryImpl implements ReviewRepository {
  ReviewRepositoryImpl(this._dataSource);

  final ReviewLocalDataSource _dataSource;

  @override
  Stream<WeeklyReview?> watchReview(DateTime weekStart) => guardDatabaseStream(
    _dataSource
        .watchByWeek(formatLocalDate(weekStart))
        .map((row) => row == null ? null : ReviewMapper.fromRow(row)),
    message: 'Could not load the weekly review.',
    code: 'review.weeklyLoadFailed',
  );

  @override
  Future<void> saveReview(WeeklyReview review) => guardDatabase(
    () => _dataSource.save(ReviewMapper.toCompanion(review)),
    message: 'Could not save the notes.',
    code: 'review.weeklySaveFailed',
    duplicateMessage: 'A review with this id already exists.',
    duplicateCode: 'review.duplicateId',
  );
}
