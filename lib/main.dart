import 'package:flutter/foundation.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:material_ui/material_ui.dart';

part 'screens.dart';

void main() {
  if (kIsWeb) usePathUrlStrategy();
  runApp(const TodoApp());
}

class Todo {
  const Todo({
    required this.id,
    required this.title,
    this.note = '',
    this.dueDate,
    this.done = false,
  });

  final int id;
  final String title;
  final String note;
  final DateTime? dueDate;
  final bool done;

  Todo copyWith({
    String? title,
    String? note,
    DateTime? dueDate,
    bool clearDueDate = false,
    bool? done,
  }) => Todo(
    id: id,
    title: title ?? this.title,
    note: note ?? this.note,
    dueDate: clearDueDate ? null : dueDate ?? this.dueDate,
    done: done ?? this.done,
  );
}

class TodoStore extends ChangeNotifier {
  final List<Todo> _todos = [
    Todo(
      id: 1,
      title: 'Plan the week',
      note: 'Pick three priorities',
      dueDate: DateTime.now().add(const Duration(days: 2)),
    ),
    const Todo(id: 2, title: 'Explore Flutter themes', done: true),
  ];
  int _nextId = 3;

  List<Todo> get todos => List.unmodifiable(_todos);

  Todo? find(int? id) {
    for (final todo in _todos) {
      if (todo.id == id) return todo;
    }
    return null;
  }

  void save(String title, String note, DateTime? dueDate, {int? id}) {
    if (id == null) {
      _todos.insert(
        0,
        Todo(id: _nextId++, title: title, note: note, dueDate: dueDate),
      );
    } else {
      final index = _todos.indexWhere((todo) => todo.id == id);
      if (index < 0) return;
      _todos[index] = _todos[index].copyWith(
        title: title,
        note: note,
        dueDate: dueDate,
        clearDueDate: dueDate == null,
      );
    }
    notifyListeners();
  }

  void toggle(int id) {
    final index = _todos.indexWhere((todo) => todo.id == id);
    if (index < 0) return;
    _todos[index] = _todos[index].copyWith(done: !_todos[index].done);
    notifyListeners();
  }

  ({Todo todo, int index})? remove(int id) {
    final index = _todos.indexWhere((todo) => todo.id == id);
    if (index < 0) return null;
    final todo = _todos.removeAt(index);
    notifyListeners();
    return (todo: todo, index: index);
  }

  void restore(({Todo todo, int index}) removed) {
    if (find(removed.todo.id) != null) return;
    _todos.insert(removed.index.clamp(0, _todos.length), removed.todo);
    notifyListeners();
  }
}

void deleteTodo(
  BuildContext context,
  TodoStore store,
  int id, {
  bool closeDetail = false,
}) {
  final removed = store.remove(id);
  if (removed == null) return;
  final messenger = ScaffoldMessenger.of(context);
  if (closeDetail) Navigator.of(context).pop();
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: const Text('Todo deleted'),
      duration: const Duration(seconds: 8),
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () => store.restore(removed),
      ),
    ),
  );
}

class TodoApp extends StatefulWidget {
  const TodoApp({super.key});

  @override
  State<TodoApp> createState() => _TodoAppState();
}

class _TodoAppState extends State<TodoApp> {
  final store = TodoStore();
  ThemeMode mode = ThemeMode.system;
  Color accent = const Color(0xff6355cf);

  void updateAppearance(ThemeMode nextMode, Color nextAccent) {
    setState(() {
      mode = nextMode;
      accent = nextAccent;
    });
  }

  ThemeData makeTheme(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: brightness == Brightness.light
          ? const Color(0xfff7f6fb)
          : const Color(0xff15141d),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    store.dispose();
    super.dispose();
  }

  Route<void> route(RouteSettings settings) {
    final path = settings.name ?? '/';
    final segments = Uri.tryParse(path)?.pathSegments ?? const <String>[];
    final Widget page;
    if (path == '/') {
      page = TodoListScreen(
        store: store,
        mode: mode,
        accent: accent,
        onAppearance: updateAppearance,
      );
    } else if (segments.length == 2 && segments.first == 'todo') {
      final value = segments[1];
      page = TodoDetailScreen(
        store: store,
        isNew: value == 'new',
        id: int.tryParse(value),
      );
    } else {
      page = TodoDetailScreen(store: store, isNew: false);
    }
    return PageRouteBuilder<void>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (_, animation, secondaryAnimation) => page,
      transitionsBuilder: (_, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.06, 0),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Daylist',
      debugShowCheckedModeBanner: false,
      theme: makeTheme(Brightness.light),
      darkTheme: makeTheme(Brightness.dark),
      themeMode: mode,
      onGenerateRoute: route,
      onGenerateInitialRoutes: (initialRoute) => [
        route(const RouteSettings(name: '/')),
        if (initialRoute != '/') route(RouteSettings(name: initialRoute)),
      ],
    );
  }
}
