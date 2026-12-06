# Project Structure Rules

Organize features under:

lib/features/<feature>/
  data/
    datasources/
    repositories/
    models/
  domain/
    entities/
    repositories/
    usecases/
  presentation/
    providers/
    screens/
    widgets/

Shared infrastructure belongs in:
lib/core/
lib/shared/
lib/app/

Do not place feature-specific business logic in core.

Each feature should own its screens, providers,
use cases, and repository implementation.

Avoid circular dependencies between features.

## Additional Rules

- `lib/core/database/` holds the Drift database, table definitions and
  the database provider. Table definitions and their storage string
  constants are only imported by feature data layers, never by domain
  or presentation.
- Domain enums and entities live in the owning feature's `domain/`.
  Data-layer mappers convert between them and Drift row classes.
- Only data layers import Drift. Domain and presentation do not.
- Features do not import another feature's `data/` layer. Cross-feature
  needs (for example the dashboard reading tasks) go through the other
  feature's domain repository interface or use cases.
- Generic, feature-independent widgets (empty state, error state with
  retry, loading indicator) belong in `lib/shared/widgets/`.
- Route paths are constants in `lib/app/router.dart` (`AppRoutes`).
  Feature screens are registered there. The bottom navigation keeps
  exactly four tabs: Today, Schedule, Habits, Review. Other screens
  (for example Tasks) are full-screen routes outside the tab shell.
- Tests mirror `lib/` under `test/` (for example
  `test/features/tasks/domain/`, `test/features/tasks/data/`,
  `test/features/tasks/presentation/`).
- Migration test fixtures (SQL for each old schema version) live in
  `test/fixtures/database/`.
