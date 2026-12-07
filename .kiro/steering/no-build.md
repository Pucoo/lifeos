# No Builds Unless Asked

- Never run `flutter build` (apk, appbundle, ios, etc.), `gradlew assemble*`
  or any other release/debug build command on your own.
- Run a build only when the user explicitly asks for it in the current
  message.
- `flutter analyze`, `flutter test` and `dart format` are still allowed.
- If a task checklist includes a build step (for example "Build Android
  release"), leave it unchecked and tell the user it was not run.
