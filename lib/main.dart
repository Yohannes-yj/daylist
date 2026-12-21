import 'package:flutter/foundation.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:material_ui/material_ui.dart';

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
      page = TodoListScreen(store: store);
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
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff147d72)),
        scaffoldBackgroundColor: const Color(0xfff5f5ef),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      onGenerateRoute: route,
      onGenerateInitialRoutes: (initialRoute) => [
        route(const RouteSettings(name: '/')),
        if (initialRoute != '/') route(RouteSettings(name: initialRoute)),
      ],
    );
  }
}

class TodoListScreen extends StatelessWidget {
  const TodoListScreen({super.key, required this.store});
  final TodoStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daylist'), centerTitle: false),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: AnimatedBuilder(
            animation: store,
            builder: (context, _) {
              final todos = store.todos;
              final completed = todos.where((todo) => todo.done).length;
              final progress = todos.isEmpty ? 0.0 : completed / todos.length;
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xff173e3b),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'YOUR DAY',
                          style: TextStyle(
                            color: Color(0xffa4dfc9),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Todo overview',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$completed of ${todos.length} completed',
                          style: const TextStyle(color: Color(0xffd2e5dd)),
                        ),
                        const SizedBox(height: 16),
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: progress),
                          duration: const Duration(milliseconds: 300),
                          builder: (_, value, _) => LinearProgressIndicator(
                            value: value,
                            minHeight: 8,
                            borderRadius: BorderRadius.circular(8),
                            backgroundColor: const Color(0xff355b55),
                            color: const Color(0xffa4dfc9),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Todos',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  if (todos.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Your todo list is empty.'),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: () =>
                                Navigator.of(context).pushNamed('/todo/new'),
                            icon: const Icon(Icons.add),
                            label: const Text('Add your first todo'),
                          ),
                        ],
                      ),
                    )
                  else
                    for (final todo in todos)
                      TodoCard(
                        key: ValueKey(todo.id),
                        todo: todo,
                        onToggle: () => store.toggle(todo.id),
                        onOpen: () =>
                            Navigator.of(context).pushNamed('/todo/${todo.id}'),
                        onDelete: () => deleteTodo(context, store, todo.id),
                      ),
                ],
              );
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add todo',
        onPressed: () => Navigator.of(context).pushNamed('/todo/new'),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class TodoCard extends StatelessWidget {
  const TodoCard({
    super.key,
    required this.todo,
    required this.onToggle,
    required this.onOpen,
    required this.onDelete,
  });
  final Todo todo;
  final VoidCallback onToggle;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: todo.done ? const Color(0xffe4eee7) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xffdce3da)),
      ),
      child: Row(
        children: [
          Checkbox(value: todo.done, onChanged: (_) => onToggle()),
          Expanded(
            child: InkWell(
              onTap: onOpen,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      todo.title,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        decoration: todo.done
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    if (todo.dueDate != null)
                      Text(
                        'Due ${MaterialLocalizations.of(context).formatMediumDate(todo.dueDate!)}',
                        style: const TextStyle(color: Color(0xff53635e)),
                      ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Delete todo',
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}

class TodoDetailScreen extends StatefulWidget {
  const TodoDetailScreen({
    super.key,
    required this.store,
    required this.isNew,
    this.id,
  });
  final TodoStore store;
  final bool isNew;
  final int? id;

  @override
  State<TodoDetailScreen> createState() => _TodoDetailScreenState();
}

class _TodoDetailScreenState extends State<TodoDetailScreen> {
  late final TextEditingController title;
  late final TextEditingController note;
  DateTime? dueDate;

  @override
  void initState() {
    super.initState();
    final todo = widget.isNew ? null : widget.store.find(widget.id);
    title = TextEditingController(text: todo?.title ?? '');
    note = TextEditingController(text: todo?.note ?? '');
    dueDate = todo?.dueDate;
  }

  @override
  void dispose() {
    title.dispose();
    note.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: dueDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100, 12, 31),
    );
    if (selected != null && mounted) setState(() => dueDate = selected);
  }

  void save() {
    if (title.text.trim().isEmpty) return;
    widget.store.save(
      title.text.trim(),
      note.text.trim(),
      dueDate,
      id: widget.isNew ? null : widget.id,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isNew && widget.store.find(widget.id) == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Todo')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Todo not found'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () =>
                    Navigator.of(context)
                        .pushNamedAndRemoveUntil('/', (route) => false),
                child: const Text('Back to list'),
              ),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(widget.isNew ? 'New todo' : 'Todo detail')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                widget.isNew ? 'Create a todo' : 'Edit todo',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: title,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Title (required)',
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: note,
                decoration: const InputDecoration(labelText: 'Note (optional)'),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: pickDate,
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text(
                  dueDate == null
                      ? 'Choose due date (optional)'
                      : MaterialLocalizations.of(context)
                            .formatMediumDate(dueDate!),
                ),
              ),
              if (dueDate != null)
                TextButton(
                  onPressed: () => setState(() => dueDate = null),
                  child: const Text('Clear due date'),
                ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: title.text.trim().isEmpty ? null : save,
                icon: const Icon(Icons.check),
                label: const Text('Save'),
              ),
              if (!widget.isNew) ...[
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () => deleteTodo(
                    context,
                    widget.store,
                    widget.id!,
                    closeDetail: true,
                  ),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
