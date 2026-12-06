import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'clock.dart';

/// The app clock. Tests override it with a fixed time.
final clockProvider = Provider<Clock>((ref) => systemClock);
