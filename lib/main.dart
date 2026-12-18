import 'package:flutter/material.dart';

void main() {
  runApp(const TodoApp());
}

class Todo {
  String title;
  bool isCompleted;

  Todo({required this.title, this.isCompleted = false});
}

class TodoApp extends StatefulWidget {
  const TodoApp({super.key});

  @override
  State<TodoApp> createState() => _TodoAppState();
}

class _TodoAppState extends State<TodoApp> {
  bool isDarkMode = false;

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
      home: HomeScreen(
        isDarkMode: isDarkMode,
        onThemeChanged: () {
          setState(() {
            isDarkMode = !isDarkMode;
          });
        },
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onThemeChanged;

  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isAddButtonHovered = false;

  List<Todo> todos = [
    Todo(title: 'Study Web Systems'),
    Todo(title: 'Swimming Training'),
    Todo(title: 'Study Statistics'),
    Todo(title: 'Read a book'),
    Todo(title: 'Practice programming'),
    Todo(title: 'Review class notes'),
  ];

  void addTask(String title) {
    setState(() {
      todos.add(Todo(title: title));
    });
  }

  void editTask(int index, String title) {
    setState(() {
      todos[index].title = title;
    });
  }

  void toggleTask(int index) {
    setState(() {
      todos[index].isCompleted = !todos[index].isCompleted;
    });
  }

  void deleteTask(int index) {
    final deletedTask = todos[index];

    setState(() {
      todos.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${deletedTask.title} deleted'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () {
            setState(() {
              final restoreIndex = index.clamp(0, todos.length).toInt();
              todos.insert(restoreIndex, deletedTask);
            });
          },
        ),
      ),
    );
  }

  Future<void> openTaskScreen({int? index}) async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => TaskScreen(
          initialTitle: index == null ? '' : todos[index].title,
          isEditing: index != null,
        ),
      ),
    );

    if (result != null && result.trim().isNotEmpty) {
      if (index == null) {
        addTask(result.trim());
      } else {
        editTask(index, result.trim());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final completedCount = todos.where((todo) => todo.isCompleted).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tasks',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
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
                const SizedBox(height: 8),
                Text(
                  '$completedCount of ${todos.length} tasks completed',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: todos.isEmpty ? 0 : completedCount / todos.length,
                  minHeight: 7,
                  borderRadius: BorderRadius.circular(10),
                ),
              ],
            ),
          ),
          Expanded(
            child: todos.isEmpty
                ? const Center(
                    child: Text(
                      'No tasks yet. Add your first task!',
                      style: TextStyle(fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: todos.length,
                    itemBuilder: (context, index) {
                      final todo = todos[index];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: Checkbox(
                            value: todo.isCompleted,
                            onChanged: (_) => toggleTask(index),
                          ),
                          title: AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 250),
                            style: TextStyle(
                              fontSize: 16,
                              decoration: todo.isCompleted
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              color: todo.isCompleted
                                  ? Colors.grey
                                  : Theme.of(context).colorScheme.onSurface,
                            ),
                            child: Text(todo.title),
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'edit') {
                                openTaskScreen(index: index);
                              } else if (value == 'delete') {
                                deleteTask(index);
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'edit',
                                child: Text('Edit'),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete'),
                              ),
                            ],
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
            onPressed: () => openTaskScreen(),
            icon: const Icon(Icons.add),
            label: const Text('Add Task'),
          ),
        ),
      ),
    );
  }
}

class TaskScreen extends StatefulWidget {
  final String initialTitle;
  final bool isEditing;

  const TaskScreen({
    super.key,
    required this.initialTitle,
    required this.isEditing,
  });

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  late TextEditingController controller;

  @override
  void initState() {
    super.initState();
    controller = TextEditingController(text: widget.initialTitle);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void saveTask() {
    if (controller.text.trim().isEmpty) return;
    Navigator.pop(context, controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.isEditing ? 'Edit Task' : 'Add Task')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'What needs to be done?',
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: controller,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Enter your task...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.edit),
              ),
              onSubmitted: (_) => saveTask(),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: saveTask,
              child: Text(widget.isEditing ? 'Update Task' : 'Save Task'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}
