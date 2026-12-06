/// Task lifecycle states (design.md section 6.3).
enum TaskStatus {
  todo('To do'),
  inProgress('In progress'),
  done('Done'),
  archived('Archived');

  const TaskStatus(this.label);

  /// Human-readable name, used in messages and the UI.
  final String label;
}
