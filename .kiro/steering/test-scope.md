# Run Only Affected Tests

- Do not run the whole test suite (`flutter test` with no path) on your own.
- Run only the tests for what changed and what it affects, by path, for
  example `flutter test test/features/tasks test/l10n`.
- Work out what is affected from the change:
  - Changed files in `lib/features/<feature>/` -> `test/features/<feature>/`.
  - Changed shared code (`lib/core/`, `lib/shared/`, `lib/app/`,
    `lib/l10n/`) -> its mirrored tests plus the tests of the features that
    import it.
  - Changed ARB texts (`l10n_parts/`) -> `test/l10n/` and the presentation
    tests of the features whose keys changed.
  - Database or migration change -> `test/core/database/` and the data tests
    of the affected features.
- Run the full suite only when the user explicitly asks for it in the
  current message.
- `flutter analyze` may still run on the whole project.
- Tell the user which tests were run.
