/// Returns the current time. Injected wherever "now" is needed so tests can
/// control time (tech.md "Time").
typedef Clock = DateTime Function();

/// The real clock.
DateTime systemClock() => DateTime.now();
