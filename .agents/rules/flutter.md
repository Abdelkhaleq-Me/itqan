---
description: Flutter development standards and architecture rules for Itqan
globs: lib/**/*.dart, test/**/*.dart
---

# Flutter Guidelines for Itqan

- **Feature-first structure**: Every feature in `lib/features/<feature_name>/` must have:
  - `data/`: Repositories and DTOs
  - `domain/`: Pure models and entities
  - `presentation/`: Widgets, screens, and Riverpod providers
- **State Management**: Use `AsyncNotifier` or `Notifier` from `flutter_riverpod`.
- **Navigation**: Use declarative routing with `go_router`. Every route must respect authentication and role guards.
- **Null Safety & Lints**: Adhere strictly to `flutter_lints`. No unhandled nulls or raw exceptions.
- **Pure Functions**: Quranic transformations (e.g. `AyahId` to Surah/Ayah, Thumn calculation) must be pure and unit tested in `test/`.
- **Localization**: No hardcoded Arabic strings in presentation widgets. Put strings in `lib/l10n/app_ar.arb`.
