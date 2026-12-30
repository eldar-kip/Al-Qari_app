---
name: flutter-codegen
description: >-
  Runs and verifies Dart build_runner code generation for Freezed, json_serializable,
  and riverpod_annotation. Use after creating or editing @freezed, @JsonSerializable,
  or @riverpod classes.
---

# Flutter Codegen

## Steps
1. Ensure `part '<file>.freezed.dart';` and/or `part '<file>.g.dart';` directives match the filename.
2. Run code generation:
   ```sh
   dart run build_runner build --delete-conflicting-outputs
   ```
3. Verify generated files compiled cleanly:
   ```sh
   dart analyze
   ```

## Troubleshooting
- If `build_runner` fails on stale cache, run `dart run build_runner clean` then re-run step 2.
- Never manually edit `.freezed.dart` or `.g.dart` files.
