import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/app_provider_observer.dart';

void main() {
  runApp(
    const ProviderScope(observers: [AppProviderObserver()], child: LifeOsApp()),
  );
}
