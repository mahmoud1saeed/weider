# ✨ Features

A complete breakdown of everything Weider does.

---

## 👥 Member Management

- Add new members
- Edit existing members
- Delete members
- Instant search across all members
- View all members in a list
- Store member notes
- Store membership price
- Store phone number
- Store profile image
- Each member has a unique ID generated via **UUID**

---

## 📅 Subscription Management

- Each member can have **one or multiple subscriptions**
- Each subscription stores:
  - Start date
  - Subscription interval
  - Price
- Supported intervals: **Daily, Weekly, Monthly, Yearly**
- Automatically calculated:
  - Expiration date
  - Remaining days
  - Active / expired status
- **Renewing** a subscription creates a new entry automatically while **preserving the full subscription history** of the member

---

## 🖼️ Image Management

A dedicated `ImageManager` handles all image operations:

- Picking images from the gallery
- Local image storage
- Automatic image naming using UUID
- Automatic image retrieval
- Image existence checking
- Image migration between application versions

Instead of storing absolute file paths (which break across devices/versions), Weider stores only the **image name** inside Hive — making the app fully portable and migration-safe.

---

## 📴 Offline-First

- Works completely without an internet connection
- All data stored locally via **Hive**
- Instant app launch
- All operations run locally with no backend dependency

---

## 🗄️ Hive Database

- Stored entities: **Users, Subscriptions, Settings**
- Includes:
  - TypeAdapters
  - Custom Hive managers
  - Database initialization logic
  - Database version migration system

### Migration Examples

- Migrating old image paths to the new image storage system
- Adding new fields to existing models without losing previous data
- Automatically updating existing local records on version upgrades

---

## 💾 Backup & Restore

See [`BACKUP_RESTORE.md`](BACKUP_RESTORE.md) for the full deep dive. In short:

- Full export of all app data to a single ZIP file (`users.csv` + `images/`)
- CSV export/import with UTF-8, Arabic & English support
- ZIP extraction, image restoration, duplicate handling, and real-time progress tracking on import
- Custom exception hierarchy for safe, graceful error handling

---

## 🔔 Notifications

- Local notifications scheduled for subscription expiry reminders
- Initialized during application startup
- Built with `flutter_local_notifications` + `timezone`

---

## 🌍 Localization

- Full support for **English** and **Arabic**
- Users can switch languages directly from Settings using a segmented selector
- No app restart required
- All user-facing strings pulled from localization files

---

## 🌗 Theming

- **Light Mode** and **Dark Mode**
- Centralized theme system managing:
  - Colors
  - Typography
  - Input decorations
  - Buttons
  - Cards
  - Dialogs
- Custom text extensions keep typography consistent app-wide

---

## 🎨 UI

Follows **Material Design** principles:

- Responsive layouts
- Reusable widgets
- Consistent spacing
- Modern cards
- Custom dialogs
- Import progress dialog
- Confirmation dialogs
- Settings screen
- Smooth animations

---

## ⚙️ Settings

From the Settings page, users can:

- Switch application language
- Change application theme
- Export backup
- Import backup

---

## 🗂️ File Management Services

Each with a single, focused responsibility:

| Service | Responsibility |
| --- | --- |
| `HiveManager` | Database initialization & access |
| `ImageManager` | All image operations |
| `CsvService` | CSV export/import logic |
| `ZipService` | ZIP compression/extraction |
| `ExportService` | Orchestrates full backup export |
| `ImportService` | Orchestrates full backup import |

---

## ✅ Code Quality Practices

- Clean Architecture
- SOLID principles
- Repository Pattern
- Separation of concerns
- Reusable widgets
- Generic utilities
- Extension methods
- Custom exceptions
- Feature-first folder structure
