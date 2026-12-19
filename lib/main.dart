import 'package:material_ui/material_ui.dart';

void main() => runApp(const TodoApp());

class Task {
  const Task({
    required this.id,
    required this.title,
    this.notes = '',
    this.done = false,
  });

  final int id;
  final String title;
  final String notes;
  final bool done;

  Task copyWith({String? title, String? notes, bool? done}) => Task(
    id: id,
    title: title ?? this.title,
    notes: notes ?? this.notes,
    done: done ?? this.done,
  );
}

// Both screens share this in-memory store.
class TaskStore extends ChangeNotifier {
  final List<Task> _tasks = [
    const Task(id: 1, title: 'Plan the week', notes: 'Pick three priorities'),
    const Task(id: 2, title: 'Explore Flutter themes', done: true),
  ];
  int _nextId = 3;

  List<Task> get tasks => List.unmodifiable(_tasks);
  int get completed => _tasks.where((task) => task.done).length;

  void save(String title, String notes, {int? id}) {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index < 0) {
      _tasks.insert(0, Task(id: _nextId++, title: title, notes: notes));
    } else {
      _tasks[index] = _tasks[index].copyWith(title: title, notes: notes);
    }
    notifyListeners();
  }

  void toggle(int id) {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index < 0) return;
    _tasks[index] = _tasks[index].copyWith(done: !_tasks[index].done);
    notifyListeners();
  }

  ({Task task, int index})? remove(int id) {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index < 0) return null;
    final task = _tasks.removeAt(index);
    notifyListeners();
    return (task: task, index: index);
  }

  void restore(({Task task, int index}) removed) {
    if (_tasks.any((task) => task.id == removed.task.id)) return;
    final index = removed.index.clamp(0, _tasks.length);
    _tasks.insert(index, removed.task);
    notifyListeners();
  }
}

class TodoApp extends StatefulWidget {
  const TodoApp({super.key});

  @override
  State<TodoApp> createState() => _TodoAppState();
}

class _TodoAppState extends State<TodoApp> {
  final store = TaskStore();

  @override
  void dispose() {
    store.dispose();
    super.dispose();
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
      home: TaskListScreen(store: store),
      onGenerateRoute: (settings) {
        if (settings.name != '/task') return null;
        final task = settings.arguments as Task?;
        return PageRouteBuilder<void>(
          settings: settings,
          transitionDuration: const Duration(milliseconds: 260),
          pageBuilder: (_, animation, secondaryAnimation) =>
              TaskEditorScreen(store: store, task: task),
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
      },
    );
  }
}

class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key, required this.store});
  final TaskStore store;

  void deleteTask(BuildContext context, Task task) {
    final removed = store.remove(task.id);
    if (removed == null) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: const Text('Task deleted'),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => store.restore(removed),
        ),
      ),
    );
  }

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
              final tasks = store.tasks;
              final progress = tasks.isEmpty
                  ? 0.0
                  : store.completed / tasks.length;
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
                          'Task overview',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${store.completed} of ${tasks.length} completed',
                          style: const TextStyle(
                            color: Color(0xffd2e5dd),
                            fontSize: 16,
                          ),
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
                    'Tasks',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  if (tasks.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Text('No tasks yet. Add one to get started.'),
                    )
                  else
                    for (final task in tasks)
                      TaskCard(
                        key: ValueKey(task.id),
                        task: task,
                        onToggle: () => store.toggle(task.id),
                        onEdit: () =>
                            Navigator.of(context)
                                .pushNamed('/task', arguments: task),
                        onDelete: () => deleteTask(context, task),
                      ),
                ],
              );
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).pushNamed('/task'),
        icon: const Icon(Icons.add),
        label: const Text('Add task'),
      ),
    );
  }
}

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: task.done ? const Color(0xffe4eee7) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xffdce3da)),
      ),
      child: Row(
        children: [
          Checkbox(value: task.done, onChanged: (_) => onToggle()),
          Expanded(
            child: InkWell(
              onTap: onEdit,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        decoration: task.done
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    if (task.notes.isNotEmpty)
                      Text(
                        task.notes,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Color(0xff53635e)),
                      ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Edit task',
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete task',
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}

class TaskEditorScreen extends StatefulWidget {
  const TaskEditorScreen({super.key, required this.store, this.task});
  final TaskStore store;
  final Task? task;

  @override
  State<TaskEditorScreen> createState() => _TaskEditorScreenState();
}

class _TaskEditorScreenState extends State<TaskEditorScreen> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController title;
  late final TextEditingController notes;

  @override
  void initState() {
    super.initState();
    title = TextEditingController(text: widget.task?.title ?? '');
    notes = TextEditingController(text: widget.task?.notes ?? '');
  }

  @override
  void dispose() {
    title.dispose();
    notes.dispose();
    super.dispose();
  }

  void save() {
    if (!formKey.currentState!.validate()) return;
    widget.store.save(
      title.text.trim(),
      notes.text.trim(),
      id: widget.task?.id,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.task != null;
    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Edit task' : 'Add task')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Form(
            key: formKey,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  editing ? 'Update your task' : 'Create a task',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: title,
                  decoration: const InputDecoration(
                    labelText: 'Task title',
                    hintText: 'e.g. Read a chapter',
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter a task title'
                      : null,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: notes,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: save,
                  icon: const Icon(Icons.check),
                  label: Text(editing ? 'Save changes' : 'Create task'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
