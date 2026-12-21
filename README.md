# Daylist

A two-screen Flutter todo app with due dates, completion, editing and deletion with Undo.

## Run

Install Flutter, open a terminal in the project folder, then run

```powershell
flutter pub get
flutter run -d chrome
```

The list is at `/`. Use **+** to open `/todo/new` or tap a todo to open `/todo/:id`. An unknown ID shows **Todo not found**. On a web host, configure it to serve `index.html` for routes such as `/todo/1`.

## Design

The app uses a shared `ChangeNotifier` store, a Material theme, animated cards and progress, and a fade and slide transition between screens. Todos live in memory and reset when the app restarts.

## AI usage

OpenAI Codex helped implement the app and write this README. It was used to speed up the initial setup and clarify routing and state management.

## Demo

Record a one-minute Loom video showing add, mark done, delete, Undo and edit. Add the Loom link here after recording.
