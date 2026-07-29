# 🤝 Contributing to Weider

Thanks for your interest in contributing! This document covers everything you need to get started.

---

## Getting Started

1. Fork the repository
2. Clone your fork:
   ```bash
   git clone https://github.com/mahmoudsaeedm24/weider.git
   ```
3. Install dependencies:
   ```bash
   flutter pub get
   ```
4. Create a feature branch:
   ```bash
   git checkout -b feature/your-feature-name
   ```

---

## Project Structure

Please read [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) before contributing — Weider follows Clean Architecture with a feature-first structure, and new code should follow the existing layering (Presentation / Domain / Data / Core).

---

## Guidelines

- Follow the existing folder structure — new features go under `lib/features/<feature_name>/` with their own `presentation/`, `domain/`, and `data/` subfolders
- Keep business logic in the Domain layer — no Hive or UI imports there
- Use `GetIt` for any new dependency registration
- Add Hive TypeAdapters for any new persisted model, and handle migration if you're modifying an existing model
- Match the existing localization pattern for any new user-facing strings (English + Arabic)
- Run `flutter analyze` and fix any warnings before opening a PR

---

## Commit Messages

Use clear, descriptive commit messages, e.g.:

```
feat(subscriptions): add yearly renewal auto-calculation
fix(backup): handle duplicate images during import
docs(readme): update architecture diagram
```

---

## Submitting a Pull Request

1. Make sure your branch is up to date with `main`
2. Ensure the app builds and runs without errors
3. Open a PR with a clear description of what changed and why
4. Link any related issues

---

## Reporting Bugs / Requesting Features

Please open an issue and include:

- Steps to reproduce (for bugs)
- Expected vs actual behavior
- Flutter/Dart version and platform (Android/iOS)

Thanks for helping improve Weider! 🏋️
