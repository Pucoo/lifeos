import '../../../../core/failures/failure.dart';

/// Maximum name length after trimming. Matches the Drift column check.
const habitNameMaxLength = 200;

/// The user-editable content of a habit, as entered in the form.
///
/// Use [normalized] before saving. It throws [ValidationFailure] for invalid
/// input (design.md section 12.1).
class HabitInput {
  const HabitInput({
    required this.name,
    this.description,
    required this.weekdays,
  });

  final String name;
  final String? description;

  /// ISO weekdays 1-7. Must not be empty.
  final Set<int> weekdays;

  HabitInput normalized() {
    final description = this.description?.trim();
    return HabitInput(
      name: normalizeHabitName(name),
      description: (description == null || description.isEmpty)
          ? null
          : description,
      weekdays: normalizeHabitWeekdays(weekdays),
    );
  }
}

/// Trims the name. Rejects empty names and names over [habitNameMaxLength]
/// characters. Internal whitespace and case are kept.
String normalizeHabitName(String raw) {
  final name = raw.trim();
  if (name.isEmpty) {
    throw const ValidationFailure(
      'Name is required.',
      code: 'habit.nameRequired',
    );
  }
  if (name.length > habitNameMaxLength) {
    throw const ValidationFailure(
      'Name must be at most $habitNameMaxLength characters.',
      code: 'habit.nameTooLong',
      args: {'max': habitNameMaxLength},
    );
  }
  return name;
}

/// Requires at least one weekday and only values 1-7.
Set<int> normalizeHabitWeekdays(Set<int> weekdays) {
  if (weekdays.isEmpty) {
    throw const ValidationFailure(
      'Choose at least one day of the week.',
      code: 'habit.weekdaysRequired',
    );
  }
  if (weekdays.any((day) => day < 1 || day > 7)) {
    throw const ValidationFailure(
      'Days of the week must be Monday to Sunday.',
      code: 'habit.weekdaysInvalid',
    );
  }
  return Set.unmodifiable(weekdays);
}
