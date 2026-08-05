<div align="center">

# 🏋️ Weider

### Offline-First Gym Membership Management System

**Replace paper records and spreadsheets with a fast, reliable, and modern solution — built for gyms that can't afford downtime.**

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Hive](https://img.shields.io/badge/Database-Hive-FFCF3E?style=for-the-badge)](https://pub.dev/packages/hive)
[![License](https://img.shields.io/badge/License-MIT-green.svg?style=for-the-badge)](LICENSE)

[Features](#-key-features) • [Architecture](#-architecture) • [Tech Stack](#-tech-stack) • [Getting Started](#-getting-started) • [Roadmap](#-roadmap) • [Docs](#-full-documentation)

</div>

---

## 📌 Overview

**Weider** is a Flutter application built for gym owners, personal trainers, and fitness centers who need a **fast, offline, and dependable** way to manage members, subscriptions, payments, and reminders — without relying on the internet or fragile spreadsheets.

Every feature is designed around one principle: **the app must always work, even with zero connectivity, and never lose data.**

> 💡 **For business readers:** Weider solves a real, everyday pain point for gym owners — unreliable spreadsheets, lost paper records, and no easy way to track who's paid and who's expired. It's built to run entirely offline, so it works in any gym, anywhere, with no subscription servers to maintain.
>
> 💻 **For developers:** Weider is built with Clean Architecture, `flutter_bloc` for state management, `GetIt` for dependency injection, and Hive as a fully offline local database — with a real backup/restore pipeline (CSV + image ZIP export) and versioned data migrations.

---

## ✨ Key Features

| Feature | Description |
| --- | --- |
| 👥 **Member Management** | Add, edit, delete, search, and view members instantly — with notes, price, phone, and profile photo |
| 📅 **Subscription Tracking** | Daily / Weekly / Monthly / Yearly plans with auto-calculated expiration, remaining days, and active/expired status |
| 🖼️ **Smart Image Handling** | UUID-based local image storage, existence checks, and safe migration between app versions |
| 📴 **100% Offline** | No internet required — instant launch, all data stored and processed locally via Hive |
| 💾 **Backup & Restore** | Full data export/import as a ZIP (CSV + images) with progress tracking and duplicate handling |
| 🔔 **Local Notifications** | Subscription expiry reminders, scheduled on-device |
| 🌍 **Localization** | Full English & Arabic support, switchable without restarting the app |
| 🔄 **Safe Data Migration** | Automatic migration of old data/fields between app versions — users never lose their data on update |

📖 See [`docs/FEATURES.md`](docs/FEATURES.md) for the full breakdown.

---

## 🏗️ Architecture

Weider follows **Clean Architecture** with a **feature-first** folder structure, cleanly separating:

```
Presentation   →  UI, Widgets, Cubits (flutter_bloc)
Domain         →  Entities, Use Cases, Repository Interfaces
Data           →  Repository Implementations, Hive Models, Data Sources
Core           →  Shared utilities, constants, error handling, DI
```

- **State Management:** `flutter_bloc` (Cubit)
- **Dependency Injection:** `GetIt`
- **Database:** `Hive` (NoSQL, offline, fast)

📖 Full breakdown with diagrams: [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md)

---

## 🧰 Tech Stack

| Category | Technology |
| --- | --- |
| Framework | Flutter |
| Language | Dart |
| Architecture | Clean Architecture |
| State Management | flutter_bloc |
| Dependency Injection | GetIt |
| Local Database | Hive |
| File Handling | path_provider, file_picker |
| CSV | csv |
| Compression | archive |
| Localization | easy_localization |
| Notifications | flutter_local_notifications, timezone |
| Utilities | uuid, equatable |

---
## 📹 Youtube video

  [<img src="screenshots/home.jpg" width="220" alt="Home Screen" />](https://youtube.com/shorts/ArvcbRfytqg?feature=share)

## 📸 Screenshots

<div align="center">
  <img src="screenshots/home.jpg" width="220" alt="Home Screen" />
  <img src="screenshots/home_en.jpg" width="220" alt="Home Screen" />
  <img src="screenshots/user_info.jpg" width="220" alt="Member Details" />
  <img src="screenshots/weider_share.jpg" width="220" alt="Send to weider" />
  <img src="screenshots/register_en.jpg" width="220" alt="Register New Athlete" />
  <img src="screenshots/supscription.jpg" width="220" alt="Subscriptions" />
</div>

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (stable channel)
- Dart SDK
- Android Studio / VS Code with Flutter plugin

### Installation

```bash
# Clone the repository
git clone https://github.com/mahmoudsaeedm24/weider.git
cd weider

# Install dependencies
flutter pub get

# Generate Hive adapters / build files (if applicable)
flutter pub run build_runner build --delete-conflicting-outputs

# Run the app
flutter run
```

---

## 💾 Backup & Restore Highlight

One of Weider's standout features is a complete **export/import pipeline**:

```plain-text
backup.zip
├── users.csv
└── images/
    ├── image1.jpg
    ├── image2.png
    └── ...
```

- UTF-8 CSV export with full Arabic & English support
- ZIP compression/extraction with real-time progress tracking
- Header & field validation on import, with a custom exception hierarchy for safe error handling

📖 Full details: [`docs/BACKUP_RESTORE.md`](docs/BACKUP_RESTORE.md)

---

## 🗺️ Roadmap

Planned features include cloud sync, Firebase authentication, revenue analytics, PDF reports, QR codes, and multi-gym support.

📖 Full roadmap: [`docs/ROADMAP.md`](docs/ROADMAP.md)

---

## 📚 Full Documentation

| Document | Description |
| --- | --- |
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | Clean Architecture layers, folder structure, and design decisions |
| [`docs/FEATURES.md`](docs/FEATURES.md) | Complete feature list, in detail |
| [`docs/BACKUP_RESTORE.md`](docs/BACKUP_RESTORE.md) | Backup, restore, CSV, and ZIP system deep dive |
| [`docs/ROADMAP.md`](docs/ROADMAP.md) | Planned features and future direction |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | How to contribute to the project |

---

## 🎯 Target Audience

- Gym owners
- Personal trainers
- Fitness centers
- Small and medium-sized gyms

---

## 📄 License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.

<div align="center">

Built with ❤️ using Flutter

</div>
