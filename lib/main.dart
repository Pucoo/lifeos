import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/app.dart';
import 'app/app_provider_observer.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Loads the date and weekday names for every language before any
  // screen formats a date.
  await initializeDateFormatting();
  runApp(
    const ProviderScope(observers: [AppProviderObserver()], child: LifeOsApp()),
  );
}
