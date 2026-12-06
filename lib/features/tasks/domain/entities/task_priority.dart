/// Task priority levels, declared from lowest to highest so that
/// [index] can be used for ordering.
enum TaskPriority {
  low('Low'),
  medium('Medium'),
  high('High');

  const TaskPriority(this.label);

  /// Human-readable name, used in the UI.
  final String label;
}
