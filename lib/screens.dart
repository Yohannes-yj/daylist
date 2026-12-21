part of 'main.dart';

const palette = <String, Color>{
  'Iris': Color(0xff6355cf),
  'Ocean': Color(0xff007c91),
  'Rose': Color(0xffb43d72),
  'Forest': Color(0xff28734f),
  'Amber': Color(0xffa85b00),
};

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({
    super.key,
    required this.store,
    required this.mode,
    required this.accent,
    required this.onAppearance,
  });
  final TodoStore store;
  final ThemeMode mode;
  final Color accent;
  final void Function(ThemeMode, Color) onAppearance;

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  late ThemeMode mode = widget.mode;
  late Color accent = widget.accent;
  int filter = 0;

  Future<void> appearance() async {
    var selectedMode = mode;
    var selectedAccent = accent;
    final result = await showDialog<({ThemeMode mode, Color accent})>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Appearance'),
          content: SizedBox(
            width: 360,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Theme mode'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final entry in {
                        ThemeMode.system: 'System',
                        ThemeMode.light: 'Light',
                        ThemeMode.dark: 'Dark',
                      }.entries)
                        ChoiceChip(
                          label: Text(entry.value),
                          selected: selectedMode == entry.key,
                          onSelected: (_) => setDialogState(() {
                            selectedMode = entry.key;
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text('Accent color'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final entry in palette.entries)
                        ChoiceChip(
                          avatar: CircleAvatar(
                            backgroundColor: entry.value,
                            radius: 8,
                          ),
                          label: Text(entry.key),
                          selected: selectedAccent == entry.value,
                          onSelected: (_) => setDialogState(() {
                            selectedAccent = entry.value;
                          }),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, (
                mode: selectedMode,
                accent: selectedAccent,
              )),
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      mode = result.mode;
      accent = result.accent;
    });
    widget.onAppearance(mode, accent);
  }

  void addTodo() => Navigator.of(context).pushNamed('/todo/new');

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final typography = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: AnimatedBuilder(
              animation: widget.store,
              builder: (context, _) {
                final todos = widget.store.todos;
                final done = todos.where((todo) => todo.done).length;
                final visible = todos
                    .where(
                      (todo) =>
                          filter == 0 || (filter == 1 ? !todo.done : todo.done),
                    )
                    .toList();
                final progress = todos.isEmpty ? 0.0 : done / todos.length;
                return ListView(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 100),
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: colors.primary,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            color: colors.onPrimary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Daylist',
                          style: typography.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1,
                          ),
                        ),
                        const Spacer(),
                        IconButton.filledTonal(
                          tooltip: 'Appearance',
                          onPressed: appearance,
                          icon: const Icon(Icons.palette_outlined),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            colors.primaryContainer,
                            colors.surfaceContainerHighest,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  MaterialLocalizations.of(context)
                                      .formatFullDate(DateTime.now()),
                                  style: typography.labelLarge?.copyWith(
                                    color: colors.onPrimaryContainer,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Your workspace',
                                  style: typography.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: colors.onSurface,
                                    letterSpacing: -1,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '$done of ${todos.length} completed',
                                  style: typography.bodyLarge?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 76,
                            height: 76,
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: progress),
                              duration: const Duration(milliseconds: 400),
                              builder: (context, value, _) => Stack(
                                alignment: Alignment.center,
                                children: [
                                  CircularProgressIndicator(
                                    value: value,
                                    strokeWidth: 7,
                                    backgroundColor: colors.surface,
                                    color: colors.primary,
                                  ),
                                  Text(
                                    '${(value * 100).round()}%',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Tasks',
                            style: typography.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.6,
                            ),
                          ),
                        ),
                        Text(
                          '${todos.length} total',
                          style: typography.labelLarge?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final entry in [
                          'All',
                          'Open',
                          'Done',
                        ].asMap().entries)
                          ChoiceChip(
                            label: Text(entry.value),
                            selected: filter == entry.key,
                            onSelected: (_) =>
                                setState(() => filter = entry.key),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    if (visible.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: colors.outlineVariant),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.inbox_outlined,
                              size: 40,
                              color: colors.primary,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              todos.isEmpty
                                  ? 'Your todo list is empty.'
                                  : 'No tasks in this view.',
                            ),
                            if (todos.isEmpty) ...[
                              const SizedBox(height: 12),
                              FilledButton.icon(
                                onPressed: addTodo,
                                icon: const Icon(Icons.add),
                                label: const Text('Add your first todo'),
                              ),
                            ],
                          ],
                        ),
                      )
                    else
                      for (final todo in visible)
                        TodoCard(
                          key: ValueKey(todo.id),
                          todo: todo,
                          onToggle: () => widget.store.toggle(todo.id),
                          onOpen: () =>
                              Navigator.of(context)
                                  .pushNamed('/todo/${todo.id}'),
                          onDelete: () =>
                              deleteTodo(context, widget.store, todo.id),
                        ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        tooltip: 'Add todo',
        onPressed: addTodo,
        icon: const Icon(Icons.add),
        label: const Text('New task'),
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
    final colors = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: todo.done ? colors.surfaceContainerLow : colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          const SizedBox(width: 6),
          Checkbox(value: todo.done, onChanged: (_) => onToggle()),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: onOpen,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 18,
                  horizontal: 4,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      todo.title,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        decoration: todo.done
                            ? TextDecoration.lineThrough
                            : null,
                        color: todo.done
                            ? colors.onSurfaceVariant
                            : colors.onSurface,
                      ),
                    ),
                    if (todo.dueDate != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Due ${MaterialLocalizations.of(context).formatMediumDate(todo.dueDate!)}',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Delete todo',
            onPressed: onDelete,
            icon: Icon(Icons.delete_outline, color: colors.onSurfaceVariant),
          ),
          const SizedBox(width: 6),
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
    final colors = Theme.of(context).colorScheme;
    final type = Theme.of(context).textTheme;
    if (!widget.isNew && widget.store.find(widget.id) == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Task')),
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
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: colors.primary,
                        child: Icon(
                          widget.isNew
                              ? Icons.edit_note
                              : Icons.description_outlined,
                          color: colors.onPrimary,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.isNew ? 'Create a task' : 'Edit task',
                              style: type.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Add the details you need to get it done.',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: colors.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Task details',
                        style: type.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 18),
                      TextField(
                        controller: title,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Title (required)',
                          prefixIcon: Icon(Icons.title),
                        ),
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: note,
                        decoration: const InputDecoration(
                          labelText: 'Note (optional)',
                          alignLabelWithHint: true,
                          prefixIcon: Icon(Icons.notes_rounded),
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 18),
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
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: title.text.trim().isEmpty ? null : save,
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Save'),
                ),
                if (!widget.isNew) ...[
                  const SizedBox(height: 8),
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
      ),
    );
  }
}
