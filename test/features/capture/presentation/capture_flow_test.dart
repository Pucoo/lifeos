import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/router.dart';
import 'package:lifeos/features/capture/domain/entities/capture.dart';

import '../../../support/app_harness.dart';
import '../../tasks/domain/fake_task_repository.dart';
import '../domain/fake_capture_repository.dart';

void _useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Capture _capture(String id, String content, {CaptureStatus? status}) => Capture(
  id: id,
  content: content,
  status: status ?? CaptureStatus.inbox,
  createdAt: DateTime.utc(2026, 3, 10, 7),
  updatedAt: DateTime.utc(2026, 3, 10, 7),
);

void main() {
  late FakeCaptureRepository captures;
  late FakeTaskRepository tasks;

  setUp(() {
    captures = FakeCaptureRepository();
    tasks = FakeTaskRepository();
  });

  Future<void> pump(WidgetTester tester, {String location = AppRoutes.today}) {
    _useTallScreen(tester);
    return pumpLifeOsApp(
      tester,
      captures: captures,
      tasks: tasks,
      location: location,
    );
  }

  testWidgets('captures with one text field from Today', (tester) async {
    await pump(tester);
    expect(find.textContaining('in Inbox'), findsNothing);

    await tester.tap(find.text('Quick capture'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '  Call the dentist  ');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Saved to Inbox'), findsOneWidget);
    expect(captures.captures.values.single.content, 'Call the dentist');
    expect(find.text('1 in Inbox'), findsOneWidget);
  });

  testWidgets('an empty capture is rejected in the sheet', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Quick capture'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Write something to capture.'), findsOneWidget);
    expect(captures.captures, isEmpty);
  });

  testWidgets('quick capture opens from the Tasks screen too', (tester) async {
    await pump(tester, location: AppRoutes.tasks);
    await tester.tap(find.byTooltip('Quick capture'));
    await tester.pumpAndSettle();
    expect(find.text('Quick capture'), findsOneWidget);
  });

  testWidgets('the Inbox converts a capture to a task without retyping', (
    tester,
  ) async {
    captures.seed(_capture('c1', 'Renew passport'));
    await pump(tester, location: AppRoutes.inbox);
    expect(find.text('Renew passport'), findsOneWidget);

    await tester.tap(find.byTooltip('Capture actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Convert to task'));
    await tester.pumpAndSettle();

    expect(tasks.tasks.values.single.title, 'Renew passport');
    expect(captures.captures, isEmpty);
    expect(find.text('Task created'), findsOneWidget);
    expect(find.text('Inbox is empty'), findsOneWidget);
  });

  testWidgets('keeps a capture as a note and lists it under Notes', (
    tester,
  ) async {
    captures.seed(_capture('c1', 'Book idea'));
    await pump(tester, location: AppRoutes.inbox);

    await tester.tap(find.byTooltip('Capture actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep as note'));
    await tester.pumpAndSettle();
    expect(find.text('Book idea'), findsNothing);

    await tester.tap(find.text('Notes'));
    await tester.pumpAndSettle();
    expect(find.text('Book idea'), findsOneWidget);
    expect(captures.captures['c1']!.status, CaptureStatus.note);
  });

  testWidgets('deleting asks first', (tester) async {
    captures.seed(_capture('c1', 'Old thought'));
    await pump(tester, location: AppRoutes.inbox);

    await tester.tap(find.byTooltip('Capture actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(captures.captures, contains('c1'));

    await tester.tap(find.byTooltip('Capture actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(captures.captures, isEmpty);
  });
}
