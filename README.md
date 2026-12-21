# Daylist

A two-screen Flutter task workspace with due dates, completion, editing and deletion with Undo.

## Run

Install Flutter, open a terminal in the project folder, then run

```powershell
flutter pub get
flutter run -d chrome
```

The list is at `/`. Use **+** to open `/todo/new` or tap a todo to open `/todo/:id`. An unknown ID shows **Todo not found**. On a web host, configure it to serve `index.html` for routes such as `/todo/1`.

## Design

The workspace includes All, Open and Done filters, an animated progress ring, and a redesigned task editor. Use the palette button to choose System, Light or Dark mode and one of five accent colors.

The app uses a shared `ChangeNotifier` store, Material themes, animated cards and progress, and a fade and slide transition between screens. Todos and appearance settings live in memory and reset when the app restarts.

## AI usage

OpenAI Codex helped implement the app and write this README. It was used to speed up the initial setup and clarify routing and state management.

## Demo

Record a one-minute Loom video showing add, mark done, delete, Undo and edit. Add the Loom link here after recording.
