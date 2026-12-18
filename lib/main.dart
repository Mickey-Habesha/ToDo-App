import 'package:flutter/material.dart';

void main() {
  runApp(const TodoApp());
}

class Todo {
  String id;
  String title;
  String note;
  DateTime? dueDate;
  bool isCompleted;

  Todo({
    required this.id,
    required this.title,
    this.note = '',
    this.dueDate,
    this.isCompleted = false,
  });
}

class TodoApp extends StatefulWidget {
  const TodoApp({super.key});

  @override
  State<TodoApp> createState() => _TodoAppState();
}

class _TodoAppState extends State<TodoApp> {
  bool isDarkMode = false;

  List<Todo> todos = [
    Todo(id: '1', title: 'Study Web Systems'),
    Todo(id: '2', title: 'Swimming Training'),
    Todo(id: '3', title: 'Study Statistics'),
    Todo(id: '4', title: 'Read a book'),
    Todo(id: '5', title: 'Practice programming'),
    Todo(id: '6', title: 'Review class notes'),
  ];

  void saveTodo(Todo todo) {
    setState(() {
      final index = todos.indexWhere((item) => item.id == todo.id);

      if (index == -1) {
        todos.add(todo);
      } else {
        todos[index] = todo;
      }
    });
  }

  void deleteTodo(String id) {
    setState(() {
      todos.removeWhere((todo) => todo.id == id);
    });
  }

  void toggleTodo(String id) {
    setState(() {
      final todo = todos.firstWhere((item) => item.id == id);
      todo.isCompleted = !todo.isCompleted;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        brightness: Brightness.light,
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),

      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),

      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,

      onGenerateRoute: (settings) {
        final routeName = settings.name ?? '/';

        if (routeName == '/') {
          return MaterialPageRoute(
            builder: (_) => HomeScreen(
              todos: todos,
              onSave: saveTodo,
              onDelete: deleteTodo,
              onToggle: toggleTodo,
              isDarkMode: isDarkMode,
              onThemeChanged: () {
                setState(() {
                  isDarkMode = !isDarkMode;
                });
              },
            ),
          );
        }

        if (routeName == '/todo/new') {
          return MaterialPageRoute(
            builder: (_) => TodoDetailScreen(
              todo: null,
              onSave: saveTodo,
              onDelete: deleteTodo,
            ),
          );
        }

        if (routeName.startsWith('/todo/')) {
          final id = routeName.substring('/todo/'.length);

          Todo? selectedTodo;

          for (final todo in todos) {
            if (todo.id == id) {
              selectedTodo = todo;
              break;
            }
          }

          if (selectedTodo == null) {
            return MaterialPageRoute(
              builder: (_) => const TodoNotFoundScreen(),
            );
          }

          return MaterialPageRoute(
            builder: (_) => TodoDetailScreen(
              todo: selectedTodo,
              onSave: saveTodo,
              onDelete: deleteTodo,
            ),
          );
        }

        return MaterialPageRoute(builder: (_) => const TodoNotFoundScreen());
      },
    );
  }
}

class HomeScreen extends StatefulWidget {
  final List<Todo> todos;
  final Function(Todo) onSave;
  final Function(String) onDelete;
  final Function(String) onToggle;
  final bool isDarkMode;
  final VoidCallback onThemeChanged;

  const HomeScreen({
    super.key,
    required this.todos,
    required this.onSave,
    required this.onDelete,
    required this.onToggle,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isAddButtonHovered = false;

  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void deleteTask(Todo todo) {
    widget.onDelete(todo.id);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${todo.title} deleted'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () {
            widget.onSave(todo);
          },
        ),
      ),
    );
  }

  Future<void> searchTodo() async {
    final controller = TextEditingController();

    final id = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Search Todo by ID'),

          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Enter Todo ID',
              border: OutlineInputBorder(),
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),

            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, controller.text.trim());
              },
              child: const Text('Search'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (!mounted || id == null || id.isEmpty) return;

    Navigator.pushNamed(context, '/todo/$id');
  }

  @override
  Widget build(BuildContext context) {
    final completedCount = widget.todos
        .where((todo) => todo.isCompleted)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tasks',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),

        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Search Todo ID',
            onPressed: searchTodo,
          ),

          IconButton(
            onPressed: widget.onThemeChanged,
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
          ),
        ],
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  '$completedCount of ${widget.todos.length} tasks completed',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),

                const SizedBox(height: 12),

                LinearProgressIndicator(
                  value: widget.todos.isEmpty
                      ? 0
                      : completedCount / widget.todos.length,
                  minHeight: 7,
                  borderRadius: BorderRadius.circular(10),
                ),
              ],
            ),
          ),

          Expanded(
            child: widget.todos.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,

                      children: [
                        const Icon(
                          Icons.task_alt,
                          size: 65,
                          color: Colors.grey,
                        ),

                        const SizedBox(height: 15),

                        const Text(
                          'No tasks yet!',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        const Text('Add your first todo to get started.'),

                        const SizedBox(height: 20),

                        FilledButton.icon(
                          onPressed: () {
                            Navigator.pushNamed(context, '/todo/new');
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Add your first todo'),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),

                    itemCount: widget.todos.length,

                    itemBuilder: (context, index) {
                      final todo = widget.todos[index];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),

                        child: ListTile(
                          onTap: () {
                            Navigator.pushNamed(context, '/todo/${todo.id}');
                          },

                          leading: Checkbox(
                            value: todo.isCompleted,

                            onChanged: (_) {
                              widget.onToggle(todo.id);
                              setState(() {});
                            },
                          ),

                          title: Text(
                            todo.title,

                            style: TextStyle(
                              fontSize: 16,

                              decoration: todo.isCompleted
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,

                              color: todo.isCompleted ? Colors.grey : null,
                            ),
                          ),

                          subtitle: todo.dueDate == null
                              ? null
                              : Text(
                                  'Due: ${formatDate(todo.dueDate!)}',
                                  style: const TextStyle(fontSize: 12),
                                ),

                          trailing: IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),

                            onPressed: () {
                              deleteTask(todo);
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),

      floatingActionButton: MouseRegion(
        cursor: SystemMouseCursors.click,

        onEnter: (_) {
          setState(() {
            isAddButtonHovered = true;
          });
        },

        onExit: (_) {
          setState(() {
            isAddButtonHovered = false;
          });
        },

        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,

          decoration: BoxDecoration(
            color: isAddButtonHovered
                ? Colors.grey.shade800
                : const Color(0xFF123B70),

            borderRadius: BorderRadius.circular(30),
          ),

          child: FloatingActionButton.extended(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            elevation: 0,
            hoverElevation: 0,

            onPressed: () {
              Navigator.pushNamed(context, '/todo/new');
            },

            icon: const Icon(Icons.add),
            label: const Text('Add Task'),
          ),
        ),
      ),
    );
  }
}

class TodoDetailScreen extends StatefulWidget {
  final Todo? todo;
  final Function(Todo) onSave;
  final Function(String) onDelete;

  const TodoDetailScreen({
    super.key,
    required this.todo,
    required this.onSave,
    required this.onDelete,
  });

  @override
  State<TodoDetailScreen> createState() => _TodoDetailScreenState();
}

class _TodoDetailScreenState extends State<TodoDetailScreen> {
  late TextEditingController titleController;
  late TextEditingController noteController;

  DateTime? selectedDate;

  bool get isEditing => widget.todo != null;

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(text: widget.todo?.title ?? '');

    noteController = TextEditingController(text: widget.todo?.note ?? '');

    selectedDate = widget.todo?.dueDate;
  }

  @override
  void dispose() {
    titleController.dispose();
    noteController.dispose();
    super.dispose();
  }

  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (date != null) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  void saveTask() {
    if (titleController.text.trim().isEmpty) return;

    final todo = Todo(
      id: widget.todo?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),

      title: titleController.text.trim(),

      note: noteController.text.trim(),

      dueDate: selectedDate,

      isCompleted: widget.todo?.isCompleted ?? false,
    );

    widget.onSave(todo);

    Navigator.pop(context);
  }

  void deleteTask() {
    if (widget.todo == null) return;

    widget.onDelete(widget.todo!.id);

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Todo Details' : 'Add Todo')),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,

          children: [
            const Text(
              'Title',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: titleController,
              autofocus: true,

              onChanged: (_) {
                setState(() {});
              },

              decoration: InputDecoration(
                hintText: 'Enter your todo title...',

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),

                prefixIcon: const Icon(Icons.edit),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Note (Optional)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: noteController,
              maxLines: 4,

              decoration: InputDecoration(
                hintText: 'Write additional details...',

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),

                alignLabelWithHint: true,
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Due Date (Optional)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            OutlinedButton.icon(
              onPressed: pickDate,

              icon: const Icon(Icons.calendar_today),

              label: Text(
                selectedDate == null
                    ? 'Choose due date'
                    : formatDate(selectedDate!),
              ),
            ),

            if (selectedDate != null)
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    selectedDate = null;
                  });
                },

                icon: const Icon(Icons.close),
                label: const Text('Remove due date'),
              ),

            const SizedBox(height: 30),

            FilledButton(
              onPressed: titleController.text.trim().isEmpty ? null : saveTask,

              child: Text(isEditing ? 'Update Todo' : 'Save Todo'),
            ),

            const SizedBox(height: 12),

            if (isEditing)
              OutlinedButton.icon(
                onPressed: deleteTask,

                icon: const Icon(Icons.delete_outline),

                label: const Text('Delete Todo'),

                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
              ),

            OutlinedButton(
              onPressed: () {
                Navigator.pop(context);
              },

              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}

class TodoNotFoundScreen extends StatelessWidget {
  const TodoNotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Todo Not Found')),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            const Icon(Icons.error_outline, size: 65, color: Colors.red),

            const SizedBox(height: 15),

            const Text(
              'Todo not found',

              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            FilledButton(
              onPressed: () {
                Navigator.pop(context);
              },

              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }
}
