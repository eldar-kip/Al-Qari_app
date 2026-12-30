---
name: flutter-verify
description: >-
  Runs formatting, static analysis, and flutter_test/mocktail verification plus a
  performance and Clean Architecture checklist. Use before completing any Flutter task.
---

# Flutter Verify

## Verification Commands
Run in order:
1. Format check:
   ```sh
   dart format --output=none --set-exit-if-changed .
   ```
2. Static analysis:
   ```sh
   dart analyze --fatal-infos
   ```
3. Test suite:
   ```sh
   flutter test
   ```

## Review Checklist
- **Boundaries:** No `data/` or `Dio` imports in `presentation/`.
- **Rebuilds:** Riverpod `ref.watch` uses `.select(...)` for granular fields; no heavy work in `build()`.
- **Widgets:** `const` constructors everywhere possible; `Key`s on dynamic/reordered list items; `ScrollController`/`AnimationController` disposed.
- **Types:** No `dynamic` leaks; exhaustive `switch` on `sealed` classes and `AsyncValue`.
