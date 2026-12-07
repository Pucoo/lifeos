/// Where a capture lives: waiting in the Inbox, or kept as a note.
enum CaptureStatus { inbox, note }

/// A quick capture (1.0 spec, section 5): free text saved first and
/// processed later. Immutable. [createdAt] and [updatedAt] are UTC instants.
class Capture {
  const Capture({
    required this.id,
    required this.content,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String content;
  final CaptureStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  @override
  bool operator ==(Object other) =>
      other is Capture &&
      other.id == id &&
      other.content == content &&
      other.status == status &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(id, content, status, createdAt, updatedAt);

  @override
  String toString() => 'Capture(id: $id, status: ${status.name})';
}
