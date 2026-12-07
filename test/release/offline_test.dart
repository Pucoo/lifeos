// Release check: the app is offline-only (product.md). It must not request
// network access and must not depend on a networking package.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the main manifest does not request the INTERNET permission', () {
    final manifest = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
    expect(manifest, isNot(contains('android.permission.INTERNET')));
  });

  test('app code does not import dart:io HttpClient or networking packages', () {
    final offenders = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final text = entity.readAsStringSync();
      if (RegExp(
        r"package:(http|dio|web_socket_channel|firebase_[a-z_]+)/|HttpClient|WebSocket\.connect",
      ).hasMatch(text)) {
        offenders.add(entity.path);
      }
    }
    expect(offenders, isEmpty);
  });

  test('pubspec has no networking dependency', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(
      RegExp(
        r'^\s+(http|dio|firebase_\w+|connectivity_plus):',
        multiLine: true,
      ).hasMatch(pubspec),
      isFalse,
    );
  });
}
