# 💾 Backup & Restore System

This is one of Weider's most important features: since the app is fully offline, users need a reliable way to back up their data and restore it — whether that's moving to a new phone, recovering from data loss, or simply keeping a safety copy.

---

## Overview

Weider exports **all application data** into a single portable ZIP file, and can restore it from that same file at any time.

### Backup Structure

```plain-text
export_weider.zip
├── users.csv
└── images/
    ├── image1.jpg
    ├── image2.png
    └── ...
```

- `users.csv` — every member's data (info, subscriptions, etc.)
- `images/` — every member's profile image, referenced by the filename stored in Hive

---

## CSV Export

- Converts every user record into CSV format
- **UTF-8 encoding** — full Arabic and English character support
- Generic CSV generation (not hardcoded to specific fields)
- Automatic header generation from the model

---

## CSV Import

When importing, the app performs several layers of validation before touching the database:

1. **Header validation** — confirms the CSV has the expected structure
2. **Required field validation** — ensures mandatory fields are present
3. **Generic field parsing** — safely parses each field type
4. **Invalid row detection** — flags rows that don't conform, without failing the whole import
5. **Exception handling** — every field is parsed safely before a model is created

---

## ZIP Handling

During import, the app automatically handles:

- ZIP extraction
- CSV loading
- Image restoration (copying images back into local storage)
- **Duplicate handling** (avoiding overwriting or duplicating existing members)
- **Progress tracking** throughout the whole process

---

## Import Progress

Large imports can take time, so Weider shows a **real-time progress dialog** with:

- Current operation (e.g. "Extracting ZIP", "Reading CSV", "Copying images", "Saving users")
- Current step / total steps
- Progress percentage

This keeps the user informed during what would otherwise be a "black box" operation — especially important for gym staff who may be importing hundreds of member records at once.

---

## Error Handling

A custom exception hierarchy ensures that malformed backups fail **gracefully** instead of crashing the app:

| Exception | Purpose |
| --- | --- |
| `AppException` | Base exception for the app |
| `CsvStructureException` | Thrown when the CSV structure itself is invalid |
| `CsvFieldException` | Thrown when an individual field fails validation/parsing |

Errors and exceptions are handled separately, so the user always gets a clear, actionable message rather than a crash.

---

## Why This Matters

For a gym owner, this system means:

- **No vendor lock-in** — their data is a portable ZIP file they fully own
- **No fear of data loss** — a single export captures everything
- **Safe upgrades** — migrating to a new device or app version doesn't risk losing member history
