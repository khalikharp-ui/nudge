
import 'package:material_ui/material_ui.dart';

// Starts the application
void main() {
  runApp(const NudgeApp());
}

// Main application and theme settings
class NudgeApp extends StatefulWidget {
  const NudgeApp({super.key});

  @override
  State<NudgeApp> createState() => _NudgeAppState();
}

class _NudgeAppState extends State<NudgeApp> {
  bool darkMode = false;

  // Changes between light and dark mode
  void changeTheme(bool value) {
    setState(() {
      darkMode = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nudge',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF8B7CF6),
        brightness:
            darkMode ? Brightness.dark : Brightness.light,
      ),
      home: HomeScreen(
        darkMode: darkMode,
        changeTheme: changeTheme,
      ),
    );
  }
}

// Task class stores information about each task
class Task {
  String title;
  bool completed;
  int priority;

  Task({
    required this.title,
    this.completed = false,
    this.priority = 1,
  });
}

// Main home screen
class HomeScreen extends StatefulWidget {
  final bool darkMode;
  final ValueChanged<bool> changeTheme;

  const HomeScreen({
    super.key,
    required this.darkMode,
    required this.changeTheme,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Stores all tasks
  List<Task> tasks = [];

  // Calculates completed tasks
  int get completedTasks {
    return tasks.where((task) => task.completed).length;
  }

  // Calculates completion progress
  double get progress {
    return tasks.isEmpty ? 0.0 : completedTasks / tasks.length;
  }

  
    // Opens the add task window
    Future<void> addTask() async {
      String taskName = '';
      double priority = 1;

      final newTask = await showDialog<Task>(
        context: context,
        builder: (context) {
          return StatefulBuilder(
            builder: (context, updateDialog) {
              return AlertDialog(
                title: const Text('New Task'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Task name input
                    TextField(
                      onChanged: (value) {
                        taskName = value;
                      },
                      decoration: const InputDecoration(
                        labelText: 'Task name',
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Priority slider
                    Text('Priority: ${priority.toInt()}'),

                    Slider(
                      value: priority,
                      min: 1,
                      max: 3,
                      divisions: 2,
                      onChanged: (value) {
                        updateDialog(() {
                          priority = value;
                        });
                      },
                    ),

                    const Text('1 = Low, 2 = Medium, 3 = High'),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),

                  FilledButton(
                    onPressed: () {
                      if (taskName.trim().isNotEmpty) {
                        Navigator.pop(
                          context,
                          Task(
                            title: taskName.trim(),
                            priority: priority.toInt(),
                          ),
                        );
                      }
                    },
                    child: const Text('Add Task'),
                  ),
                ],
              );
            },
          );
        },
      );

      // Adds the new task to the list
      if (newTask != null && mounted) {
        setState(() {
          tasks.add(newTask);
        });
      }
    }


  // Deletes a task
  void deleteTask(int index) {
    setState(() {
      tasks.removeAt(index);
    });
  }

  // Returns a color based on task priority
  Color priorityColor(int priority) {
    if (priority == 3) {
      return Colors.red;
    } else if (priority == 2) {
      return Colors.orange;
    } else {
      return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Navigation drawer
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                color: Color(0xFF8B7CF6),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.bolt,
                    size: 45,
                    color: Colors.white,
                  ),
                  Text(
                    'Nudge',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () => Navigator.pop(context),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.dark_mode),
              title: const Text('Dark Mode'),
              value: widget.darkMode,
              onChanged: widget.changeTheme,
            ),
          ],
        ),
      ),

      // Advanced scrolling layout using Slivers
      body: CustomScrollView(
        slivers: [
          // Collapsible header with gradient
          SliverAppBar(
            pinned: true,
            expandedHeight: 180,
            foregroundColor: Colors.white,
            backgroundColor: const Color(0xFF6554C0),
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                'Nudge',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                  color: Colors.white,
                ),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF6554C0),
                      Color(0xFF8B7CF6),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Icons.bolt,
                    size: 85,
                    color: Colors.white54,
                  ),
                ),
              ),
            ),
          ),

          // Daily progress section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your daily progress',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall,
                  ),
                  const SizedBox(height: 15),

                  // Progress card
                  Card(
                    elevation: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${(progress * 100).toInt()}%',
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Animated progress bar
                          TweenAnimationBuilder<double>(
                            tween: Tween<double>(
                              end: progress,
                            ),
                            duration: const Duration(
                              milliseconds: 400,
                            ),
                            builder: (context, value, child) {
                              return LinearProgressIndicator(
                                value: value,
                                minHeight: 10,
                                borderRadius:
                                    BorderRadius.circular(10),
                              );
                            },
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '$completedTasks of ${tasks.length} tasks completed',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    'My Tasks',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall,
                  ),
                ],
              ),
            ),
          ),

          // Message displayed when no tasks exist
          if (tasks.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(30),
                child: Column(
                  children: [
                    Icon(
                      Icons.assignment_outlined,
                      size: 70,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 15),
                    Text('No tasks yet!'),
                    Text('Tap + to add your first task.'),
                  ],
                ),
              ),
            ),

          // Displays the list of tasks
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final task = tasks[index];

                return AnimatedOpacity(
                  duration: const Duration(milliseconds: 300),
                  opacity: task.completed ? 0.5 : 1.0,
                  child: Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 6,
                    ),
                    child: ListTile(
                      leading: Checkbox(
                        value: task.completed,
                        onChanged: (value) {
                          setState(() {
                            task.completed = value ?? false;
                          });
                        },
                      ),
                      title: Text(
                        task.title,
                        style: TextStyle(
                          decoration: task.completed
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      ),
                      subtitle: Text(
                        'Priority: ${task.priority}',
                        style: TextStyle(
                          color: priorityColor(task.priority),
                        ),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => deleteTask(index),
                      ),
                    ),
                  ),
                );
              },
              childCount: tasks.length,
            ),
          ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 100),
          ),
        ],
      ),

      // Button used to create new tasks
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addTask,
        icon: const Icon(Icons.add),
        label: const Text('New Task'),
      ),
    );
  }
}
