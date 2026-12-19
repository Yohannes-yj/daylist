# Daylist

A two-screen Flutter todo app. Add, complete, edit and delete tasks, then use Undo to restore a deleted task.

## Run

Install Flutter, then clone this repository and open its folder in a terminal. Run the web app with:

```powershell
flutter pub get
flutter run -d chrome
```

For Android or Windows, first generate those platform files with `flutter create --platforms=android,windows .`, then use `flutter devices` and `flutter run` to select an available target.

## Design

- The list and add/edit form use a named route with a fade and slide transition.
- A shared ChangeNotifier store updates task cards and the progress indicator.
- The theme sets the app colors and form styling. Cards and progress animate as tasks change.
- Tasks are stored in memory and reset when the app restarts.

## AI usage

OpenAI Codex helped generate the initial implementation and README. It sped up the setup and helped organize routing and state management. Review the code and describe any changes you make before submitting.

## Demo

Record add, mark done, delete, Undo and edit in a one-minute Loom video. Add the video link here when available.
