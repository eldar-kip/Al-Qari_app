---
name: flutter-feature-scaffold
description: >-
  Scaffolds and enforces feature-first Clean Architecture structure (domain, data, presentation)
  with Dart 3+ sealed failures, Riverpod @riverpod providers, and go_router routes.
  Use when planning or creating a new Flutter feature.
---

# Flutter Feature Scaffold

## Directory Layout
```text
lib/features/<feature>/
├── domain/
│   ├── entities/        # Pure Dart 3+ models (immutable)
│   ├── failures/        # sealed class <Feature>Failure
│   └── repositories/    # abstract interface class <Feature>Repository
├── data/
│   ├── datasources/     # Dio remote / local sources
│   ├── models/          # @freezed + @JsonSerializable DTOs (.toEntity())
│   └── repositories/    # Repository implementations (DioException -> Failure)
└── presentation/
    ├── providers/       # @riverpod notifiers & providers
    ├── screens/         # Route-level ConsumerWidget / ConsumerStatefulWidget
    └── widgets/         # Small, const, reusable UI components
```

## Layer Rules
- `domain/` depends on nothing outside Dart stdlib and core failure/result types.
- `data/` depends on `domain/`, `Dio`, `Freezed`, and `json_serializable`.
- `presentation/` depends on `domain/`, `flutter_riverpod`, and `go_router` — **never** imports `data/` or `Dio`.
- Use Dart 3+ `sealed class` for failures/states, `record`s for lightweight multi-returns, and exhaustive `switch` expressions.
