---
description: Arabic RTL UI and mobile ergonomics standards for Itqan
globs: lib/presentation/**/*.dart, lib/features/**/presentation/**/*.dart, lib/app/theme.dart
---

# Arabic RTL UI Standards for Itqan

- **Text Directionality**: Full right-to-left (`Directionality(textDirection: TextDirection.rtl, ...)`).
- **Typography**: Use bundled Arabic font (e.g. `Tajawal` or `Cairo`) without relying on Google Fonts online download.
- **Ergonomics & Touch Targets**:
  - Minimum touch target size is 48x48 dp (`kMinInteractiveDimension`).
  - Attendance buttons and recitation grade buttons must be large, high-contrast, and operable with one hand while standing.
- **States**: Every screen must have:
  - Shimmer/spinner for loading.
  - Informative Arabic empty states with illustration or icon when lists are empty.
  - Arabic error messages with a retry button.
- **Feedback**: Immediate feedback (snackbars or haptic hints) on recitation and attendance submission.
