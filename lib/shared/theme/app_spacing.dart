/// Spacing scale used by every screen (requirement 3.2 of the 1.0 spec), so
/// paddings and gaps stay consistent instead of being chosen per screen.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double s = 8;
  static const double sm = 12;
  static const double m = 16;
  static const double l = 24;

  /// Bottom padding of lists under a floating action button, so the last
  /// item can scroll above it.
  static const double fabClearance = 88;
}
