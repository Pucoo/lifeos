import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/failures/failure.dart';

/// Reports unexpected provider errors to Flutter's error handling so they
/// are not silently swallowed (design.md section 9). Expected [Failure]s
/// are shown to the user by the screens and are not reported.
final class AppProviderObserver extends ProviderObserver {
  const AppProviderObserver();

  @override
  void providerDidFail(
    ProviderBase<Object?> provider,
    Object error,
    StackTrace stackTrace,
    ProviderContainer container,
  ) {
    if (error is Failure) return;
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'riverpod',
        context: ErrorDescription(
          'in provider ${provider.name ?? provider.runtimeType}',
        ),
      ),
    );
  }
}
