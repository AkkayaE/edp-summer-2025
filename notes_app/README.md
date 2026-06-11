# Notes — Modern Desktop Application in Flutter & Dart

A desktop notes application (Windows / macOS / Linux) built for the final
project. It follows the architectural patterns introduced in the course:

| Requirement | Implementation |
|---|---|
| State management | `provider` + two `ChangeNotifier` classes (`NotesProvider`, `ThemeProvider`) |
| Navigation | `go_router` with 4 named, parametrized routes (`/`, `/notes/new`, `/notes/:id`, `/notes/:id/edit`) |
| Local database | `drift` — `Notes` table + `NotesDao` with full CRUD, UI updates reactively via `StreamBuilder` |
| Networking | `dio` — imports sample notes from the mock REST API `jsonplaceholder.typicode.com`, JSON deserialized into `RemoteNote` model, errors shown gracefully in the UI |
| Repository pattern | `NotesRepository` integrates local (Drift) + remote (Dio) data; providers talk only to the repository |
| Dependency injection | `get_it` — DB, service, repository and providers registered in `lib/di/service_locator.dart`, wired into `MultiProvider` at startup |
| Forms & validation | Create/Edit screen uses `Form` + `TextFormField` with validation messages |
| Theming & advanced UI | Dark/light mode toggle (`ThemeProvider`), custom `CustomPaint` folded-corner `NoteCard` |
| Desktop compatibility | Mouse/keyboard oriented UI: hover tooltips, adaptive grid, dialogs |

## Features

- Create, view, edit, delete and pin notes
- Color-code notes with a 5-color palette
- Live full-text search (title + content)
- Import sample notes from a mock REST API (with loading & error states)
- Dark / light mode toggle
- Responsive note grid for desktop window sizes

## Folder structure

```
lib/
├── db/             # Drift database + DAO (CRUD)
├── di/             # get_it service locator
├── models/         # Plain Dart models (API DTOs)
├── providers/      # ChangeNotifier state management
├── repositories/   # Repository combining local DB + remote API
├── router/         # GoRouter configuration (named, parametrized routes)
├── services/       # Dio API service
├── theme/          # Light/dark themes + note color palette
├── views/          # Screens (Home, Details, Create/Edit)
├── widgets/        # Reusable custom widgets (CustomPaint note card, …)
└── main.dart       # App entry point: DI setup + MultiProvider + router
```

## Build instructions

### 1. Prerequisites

- Flutter SDK (stable channel, 3.22+) with desktop support enabled:

```bash
flutter config --enable-windows-desktop   # or --enable-macos-desktop / --enable-linux-desktop
```

- On Linux you also need the standard desktop build dependencies:

```bash
sudo apt install clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev libstdc++-12-dev
```

### 2. Install dependencies

```bash
cd notes_app
flutter pub get
```

### 3. Run the Drift build runner

The Drift database and DAO code is generated. Run once (or with `watch`
during development):

```bash
dart run build_runner build --delete-conflicting-outputs
```

### 4. API configuration

No configuration needed. The app uses the free public mock API
`https://jsonplaceholder.typicode.com` (see `lib/services/api_service.dart`).
If you want to point it at another REST API, change the `baseUrl` there.
The app works fully offline as well — only the "Import from API" action
requires a network connection.

### 5. Run the app

```bash
flutter run -d windows   # or: -d macos / -d linux
```

The Drift database file (`notes_app_db.sqlite`) is created automatically in
the platform's application support directory on first launch.
