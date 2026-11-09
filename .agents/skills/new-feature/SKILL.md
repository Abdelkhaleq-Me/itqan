---
name: new-feature
description: >-
  Use when implementing a new feature for the Itqan app. Guides the agent through
  reviewing SPEC.md, planning files across data/domain/presentation layers,
  implementation with Riverpod and go_router, testing, and verification.
---

# Implement New Feature

Follow this workflow end-to-end to build a new feature according to `docs/SPEC.md`:

1. **Review Specification**:
   - Read the relevant sections in `docs/SPEC.md` and `docs/DECISIONS.md`.
   - Clarify inputs, outputs, models, and UI states.

2. **Formulate Step-by-Step Plan**:
   - List files to add or modify across `data`, `domain`, and `presentation`.
   - Identify Riverpod providers, route additions in `go_router`, and Arabic l10n keys.

3. **Implementation**:
   - Data Layer: DTOs, datasource, and repository implementation.
   - Domain Layer: Pure entity models and business logic validators.
   - Presentation Layer: Riverpod state notifiers, screen, and specialized widgets (RTL, 48dp+ buttons).

4. **Testing & Code Quality**:
   - Add unit tests for pure domain logic and repository mapping.
   - Run: `dart format .`
   - Run: `flutter analyze`
   - Run: `flutter test`
   - Ensure 0 errors and 0 warnings.

5. **Walkthrough**:
   - Summarize code changes and provide instructions for manual device verification.
