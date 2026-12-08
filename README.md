# Task Manager (Flutter)

A task management app with local persistence, built with Flutter, Provider, and SQLite.

## Features
- Add, edit, delete (with confirmation) and complete tasks
- Title, description, due date, status, priority (Low/Medium/High)
- Search by title and filter by All / Pending / Completed (work together)
- Overdue highlighting, empty states, summary card (total/pending/completed)
- Dark mode (saved between launches)
- Tasks saved in SQLite and kept after restarting the app
- Form validation and error handling
- Unit tests

## Setup
```bash
git clone <repo-url>
cd task_manager
flutter pub get
flutter run
flutter test
flutter build apk --release
```
Requires Flutter 3.x (Dart 3+) and an Android emulator or device. SQLite (sqflite) does not run on web.

## APK
Download: <link to your release or Drive>

## Architecture
```
lib/
├── models/        Task model (toMap/fromMap/copyWith)
├── data/          DatabaseHelper (raw SQLite CRUD only)
├── repositories/  TaskRepository (abstract) + SqliteTaskRepository
├── providers/     TaskProvider (state + logic), ThemeProvider
├── screens/       TaskListScreen, TaskFormScreen
├── widgets/       TaskTile, FilterChips, SummaryCard, EmptyState, ConfirmDeleteDialog
└── utils/         Validators
```
Flow: UI -> Provider -> Repository -> DatabaseHelper -> SQLite

### Decisions
- **Provider**: simple, official and well suited to an app this size.
- **sqflite**: a real relational database; CRUD maps directly to SQL.
- **Repository interface**: the provider does not depend on SQLite, so tests use a fake repository.
- **Single visibleTasks getter**: filter, search and sort are applied in one place, so they cannot conflict.

## Packages
provider, sqflite, path, intl, shared_preferences, flutter_test

## Tests
12 unit tests covering filtering, search, combined filter + search, sorting, CRUD, summary counts, error handling, validators and model serialization.