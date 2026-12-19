# Weider — Project Refactoring Rules

This is an existing Flutter Clean Architecture app undergoing incremental optimization for organization, lightness, speed, and reliability. Follow global `~/.gemini/AGENTS.md` plus these project overrides:

## Core Guardrails
- **Preserve Behavior:** Never rewrite working screens or features from scratch. Refactor in small, verifiable steps.
- **No Unapproved Migrations:** Do not swap existing state management, routing, DI, or storage packages unless explicitly approved.
- **Protect Persisted Data:** Never change local DB schemas, storage keys, or model serialization formats without a safe migration plan.

## Optimization Priorities
1. **Lighter:** Remove dead code, unused packages, redundant assets, and bloated widgets before adding anything new.
2. **Faster:** Scope rebuilds tightly (`BlocBuilder`/`BlocSelector` or `buildWhen`), use `const` constructors, avoid heavy synchronous work on startup (`main.dart`), and dispose all controllers/streams/subscriptions.
3. **More Reliable:** Enforce explicit error/failure handling across `data` → `domain` → `presentation`, guard against null/empty/corrupted local state, and add targeted unit tests for core domain logic before refactoring it.

## Verification Per Task
- Keep changes scoped to one feature or layer per task.
- Run `dart format`, `flutter analyze`, and targeted `flutter test` after every change; zero new analyzer warnings allowed.


## Weider Stack & Protected Contracts
- **Current Stack:** `flutter_bloc` (`Cubit`), `get_it` (`lib/core/dependency_injection/di.dart`), `MaterialApp.onGenerateRoute` (`lib/core/routes.dart`, keep `Navigator 1.0` until explicitly approved), `hive_flutter`, `shared_preferences`, `flutter_local_notifications` + `timezone`, `lib/l10n/*.arb`, ZIP/CSV backup (`csv`, `archive`).
- **Protected Data Contracts:** Do NOT alter Hive `TypeId`s or `@HiveField` indices on `UserModel` / `SubscriptionModel`, `SharedPrefManager` migration flags, or existing `users.csv` column compatibility without an explicit migration.
- **Reference Plan:** Follow the prioritized phases in `AUDIT.md` one task at a time; update or check off completed items as we go.

## File Size & Modularity Rules
- **Soft Cap ~150 lines / Hard Cap 200 lines** per Dart file (excluding generated `.g.dart` and `l10n` files).
- **Single Responsibility:** One primary class, widget, or use case per file.
- **No Giant `_buildX()` Helpers:** Extract reusable or screen-specific UI sections into dedicated `StatelessWidget` files under `presentation/widgets/`.
- **Strict Clean Architecture Splits:** Keep `domain/` (entities, interfaces, usecases/services), `data/` (models, datasources, transport, coordinators), and `presentation/` (cubit, state, view, widgets) cleanly separated.