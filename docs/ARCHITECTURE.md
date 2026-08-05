# 🏗️ Architecture

Weider is built using **Clean Architecture** with a **feature-first** folder structure. This keeps business logic completely independent of the UI, makes the codebase easy to test, and allows features to be added or modified without breaking unrelated parts of the app.

---

## Layers

```
┌─────────────────────────────────────────────┐
│                Presentation                  │
│   Widgets, Screens, Cubits (flutter_bloc)    │
└───────────────────┬───────────────────────────┘
                    │ depends on
┌───────────────────▼───────────────────────────┐
│                   Domain                       │
│   Entities, Use Cases, Repository Interfaces   │
└───────────────────▲───────────────────────────┘
                    │ implements
┌───────────────────┴───────────────────────────┐
│                    Data                        │
│  Repository Implementations, Hive Models,      │
│  Data Sources (Local)                          │
└───────────────────┬───────────────────────────┘
                    │ uses
┌───────────────────▼───────────────────────────┐
│                    Core                        │
│  DI (GetIt), Error Handling, Utilities,        │
│  Constants, Theming, Localization              │
└─────────────────────────────────────────────┘
```

### Presentation Layer
- Screens and reusable widgets (Material Design)
- **Cubits** (via `flutter_bloc`) manage UI state per feature
- No business logic lives here — only UI state and user interaction

### Domain Layer
- Pure Dart, no Flutter or Hive dependencies
- Contains **Entities**, **Use Cases**, and **Repository Interfaces**
- This is the core of the app — completely independent and easily testable

### Data Layer
- Implements the repository interfaces defined in Domain
- Hive **TypeAdapters** and models live here
- Data sources abstract away how/where data is actually stored

### Core Layer
- **GetIt** for dependency injection across the app
- Shared utilities, extension methods, generic helpers
- Centralized theme system (light/dark, typography, buttons, cards, dialogs)
- Localization setup (`easy_localization`)
- Custom exception hierarchy for consistent error handling

---

## Feature-First Folder Structure

Rather than grouping files by type (`all_widgets/`, `all_models/`), Weider groups files by **feature**, with each feature internally following the Clean Architecture layers:

```
lib/
├── core/
│   ├── di/
│   ├── errors/
│   ├── theme/
│   ├── utils/
│   └── extensions/
├── features/
│   ├── members/
│   │   ├── presentation/
│   │   ├── domain/
│   │   └── data/
│   ├── subscriptions/
│   │   ├── presentation/
│   │   ├── domain/
│   │   └── data/
│   ├── backup_restore/
│   │   ├── presentation/
│   │   ├── domain/
│   │   └── data/
│   └── settings/
│       ├── presentation/
│       ├── domain/
│       └── data/
└── main.dart
```

This structure means anyone opening the repo can immediately find everything related to a single feature (e.g. "subscriptions") in one place, instead of hunting across multiple top-level folders.

---

## State Management — `flutter_bloc` (Cubit)

Weider uses **Cubit** rather than full Bloc, since most state transitions are straightforward (load → success/error) and don't require complex event-to-state mapping. Each feature has its own Cubit(s) that:

- Call use cases from the Domain layer
- Emit UI-ready states (loading, loaded, error)
- Never talk directly to Hive or any data source

---

## Dependency Injection — `GetIt`

All repositories, use cases, and services are registered in a central DI setup at app startup. This:

- Keeps constructors clean and testable
- Makes it trivial to swap implementations (e.g. for testing)
- Avoids passing dependencies manually through widget trees

---

## Database — Hive

Hive was chosen over SQLite/other solutions for its:

- Very fast read/write performance
- No native dependencies — pure Dart
- Simple key-value + typed object model, ideal for an offline-first app

### Stored Entities
- **Users** (members)
- **Subscriptions**
- **Settings**

### Migration Strategy
The project includes a **database version migration system** that:
- Migrates old image paths to the new image storage system
- Adds new fields to existing models without losing previous user data
- Automatically updates existing local records on app upgrade

This ensures users can always update the app without ever losing their saved data.

---

## Error Handling

A custom exception hierarchy separates **errors** from **exceptions**, so failures are handled gracefully instead of crashing the app:

- `AppException` — base exception type
- `CsvStructureException` — malformed CSV structure
- `CsvFieldException` — invalid/missing field during CSV parsing

---

## Why Clean Architecture Here?

For an app like Weider — which must remain reliable over years of use, across app updates, and without a backend to fall back on — Clean Architecture provides:

- **Testability** — business logic can be unit tested without Flutter or Hive
- **Maintainability** — new features (e.g. planned cloud sync) can be added without rewriting existing code
- **Safety** — strict separation makes data migrations and refactors far less risky
