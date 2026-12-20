import 'package:flutter/material.dart';

import '../../domain/models/task.dart';
import '../../domain/logic/task_service.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/task_card.dart';
import 'task_form_screen.dart';

class TasksScreen extends StatefulWidget {
  final TaskService taskService;

  const TasksScreen({
    super.key,
    required this.taskService,
  });

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  List<Task> tasks = [];

  String selectedFilter = 'All';

  final filters = ['All', 'Today', 'Upcoming', 'Completed'];

  bool isLoading = true;
  bool isBusy = false;
  String? error;

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  Future<void> loadTasks() async {
    try {
      final result = await widget.taskService.getAll();

      result.sort(
        (a, b) => a.scheduledAt.compareTo(b.scheduledAt),
      );

      if (!mounted) return;

      setState(() {
        tasks = result;
        isLoading = false;
        error = null;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        error = 'Could not load tasks';
      });
    }
  }

  List<Task> get filteredTasks {
    final now = DateTime.now();

    switch (selectedFilter) {
      case 'Today':
        return tasks.where((task) {
          return !task.isCompleted &&
              DateUtils.isSameDay(task.scheduledAt, now);
        }).toList();

      case 'Upcoming':
        return tasks.where((task) {
          return !task.isCompleted &&
              task.scheduledAt.isAfter(now) &&
              !DateUtils.isSameDay(task.scheduledAt, now);
        }).toList();

      case 'Completed':
        return tasks.where((task) {
          return task.isCompleted;
        }).toList();

      default:
        return tasks;
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> openTaskForm([Task? task]) async {
    if (isBusy) return;

    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => TaskFormScreen(
          taskService: widget.taskService,
          task: task,
        ),
      ),
    );

    if (!mounted || result == null) return;

    await loadTasks();

    if (!mounted) return;

    if (result.isNotEmpty) {
      showMessage(result);
    }
  }

  Future<void> performAction(
    Future<String?> Function() action,
  ) async {
    if (isBusy) return;

    setState(() => isBusy = true);

    try {
      final warning = await action();

      if (!mounted) return;

      await loadTasks();

      if (!mounted) return;

      if (warning != null) {
        showMessage(warning);
      }
    } catch (_) {
      if (!mounted) return;

      showMessage('Operation failed. Please try again.');
    } finally {
      if (mounted) {
        setState(() => isBusy = false);
      }
    }
  }

  Future<void> deleteTask(Task task) async {
    if (isBusy) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text(
          'Are you sure you want to delete "${task.title}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    await performAction(
      () => widget.taskService.deleteTask(task.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleTasks = filteredTasks;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello 👋',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 4),
              Text(
                "Let's get things done!",
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: filters.map((filter) {
                  return ChoiceChip(
                    label: Text(
                      filter,
                      style: TextStyle(
                        color: selectedFilter == filter
                            ? Colors.white
                            : AppTheme.titleColor,
                      ),
                    ),
                    selected: selectedFilter == filter,
                    onSelected: (value) {
                      setState(() {
                        selectedFilter = filter;
                      });
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 24),

              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    color: AppTheme.primaryColor,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    selectedFilter,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),

              const SizedBox(height: 16),

              Expanded(
                child: isLoading
                    ? const Center(
                        child: CircularProgressIndicator(),
                      )
                    : error != null
                        ? Center(
                            child: TextButton(
                              onPressed: loadTasks,
                              child: Text('$error — Retry'),
                            ),
                          )
                        : visibleTasks.isEmpty
                            ? tasks.isEmpty
                                ? const EmptyState()
                                : const Center(
                                    child: Text('No tasks in this view'),
                                  )
                            : ListView.builder(
                                padding: const EdgeInsets.only(
                                  bottom: 88,
                                ),
                                itemCount: visibleTasks.length,
                                itemBuilder: (context, index) {
                                  final task = visibleTasks[index];

                                  return TaskCard(
                                    key: ValueKey(task.id),
                                    task: task,
                                    onCompleted: (value) {
                                      if (value == null) return;

                                      performAction(
                                        () => widget.taskService
                                            .setCompleted(task, value),
                                      );
                                    },
                                    onEdit: () {
                                      openTaskForm(task);
                                    },
                                    onDelete: () {
                                      deleteTask(task);
                                    },
                                  );
                                },
                              ),
              ),
            ],
          ),
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: isBusy ? null : () => openTaskForm(),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
