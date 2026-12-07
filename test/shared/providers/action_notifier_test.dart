import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/failures/failure.dart';
import 'package:lifeos/shared/providers/action_notifier.dart';

class _Actions extends ActionNotifier {}

final _provider = AsyncNotifierProvider<_Actions, void>(_Actions.new);

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
    container.listen(_provider, (_, _) {});
  });

  _Actions actions() => container.read(_provider.notifier);

  test('returns null and ends in data when the action succeeds', () async {
    expect(await actions().run(() async => 'done'), isNull);
    expect(container.read(_provider), const AsyncData<void>(null));
  });

  test('is loading while the action runs', () async {
    final states = <AsyncValue<void>>[];
    container.listen(_provider, (_, next) => states.add(next));

    await actions().run(() async => null);

    expect(states.first, isA<AsyncLoading<void>>());
    expect(states.last, isA<AsyncData<void>>());
  });

  test('returns a Failure and keeps it in the error state', () async {
    const failure = ValidationFailure('Title is required.');

    final result = await actions().run(() async => throw failure);

    expect(result, failure);
    final state = container.read(_provider);
    expect(state.hasError, isTrue);
    expect(state.error, failure);
  });

  test('stores and rethrows an error that is not a Failure', () async {
    await expectLater(
      actions().run(() async => throw StateError('bug')),
      throwsA(isA<StateError>()),
    );
    expect(container.read(_provider).error, isA<StateError>());
  });

  test('a later success clears the error', () async {
    await actions().run(() async => throw const DatabaseFailure('x'));
    await actions().run(() async => null);
    expect(container.read(_provider).hasError, isFalse);
  });
}
