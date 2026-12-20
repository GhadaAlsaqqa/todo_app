import 'package:flutter/material.dart';

import '../../domain/models/task.dart';
import '../../domain/logic/task_service.dart';

class TaskFormScreen extends StatefulWidget {
  final TaskService taskService;
  final Task? task;

  const TaskFormScreen({super.key, required this.taskService, this.task});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final formKey = GlobalKey<FormState>();

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  bool isSaving = false;
  bool reminderChanged = false;

  bool get isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();

    final task = widget.task;

    if (task != null) {
      titleController.text = task.title;
      descriptionController.text = task.description ?? '';
      selectedDate = task.scheduledAt;
      selectedTime = TimeOfDay.fromDateTime(task.scheduledAt);
    }
  }

  Future<void> pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final lastDate = DateTime(today.year + 10, 12, 31);

    var initialDate = selectedDate ?? today;

    if (initialDate.isBefore(today) || initialDate.isAfter(lastDate)) {
      initialDate = today;
    }

    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: today,
      lastDate: lastDate,
    );

    if (!mounted || date == null) return;

    setState(() {
      selectedDate = date;
      reminderChanged = true;
    });
  }

  Future<void> pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? TimeOfDay.now(),
    );

    if (!mounted || time == null) return;

    setState(() {
      selectedTime = time;
      reminderChanged = true;
    });
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> saveTask() async {
    if (isSaving) return;

    if (formKey.currentState?.validate() != true) return;

    if (selectedDate == null || selectedTime == null) {
      showMessage('Please select a date and time');
      return;
    }

    final dateTime = isEditing && !reminderChanged
        ? widget.task!.scheduledAt
        : DateTime(
            selectedDate!.year,
            selectedDate!.month,
            selectedDate!.day,
            selectedTime!.hour,
            selectedTime!.minute,
          );

    if ((!isEditing || reminderChanged) && !dateTime.isAfter(DateTime.now())) {
      showMessage('Please choose a future reminder time');
      return;
    }

    setState(() => isSaving = true);

    try {
      String? warning;

      if (isEditing) {
        final updatedTask = widget.task!.copyWith(
          title: titleController.text.trim(),
          description: descriptionController.text.trim(),
          scheduledAt: dateTime,
        );

        warning = await widget.taskService.updateTask(updatedTask);
      } else {
        warning = await widget.taskService.addTask(
          title: titleController.text,
          description: descriptionController.text,
          scheduledAt: dateTime,
        );
      }

      if (!mounted) return;

      Navigator.pop(context, warning ?? '');
    } catch (_) {
      if (!mounted) return;

      showMessage('Could not save task. Please try again.');
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = selectedDate == null
        ? 'Select date'
        : MaterialLocalizations.of(context).formatCompactDate(selectedDate!);

    final timeLabel = selectedTime == null
        ? 'Select time'
        : selectedTime!.format(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Task' : 'Add Task'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEditing ? 'Update your task' : 'Create a new task',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'Plan your day, one task at a time.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),

                        const SizedBox(height: 24),

                        const Text('Title'),
                        const SizedBox(height: 8),

                        TextFormField(
                          controller: titleController,
                          decoration: const InputDecoration(
                            hintText: 'Enter task title',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Title is required';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 20),

                        const Text('Description'),
                        const SizedBox(height: 8),

                        TextFormField(
                          controller: descriptionController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            hintText: 'Add a note (optional)',
                          ),
                        ),

                        const SizedBox(height: 20),

                        const Text('Reminder'),
                        const SizedBox(height: 8),

                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: isSaving ? null : pickDate,
                                icon: const Icon(
                                  Icons.calendar_today,
                                  size: 18,
                                ),
                                label: Text(dateLabel),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: isSaving ? null : pickTime,
                                icon: const Icon(Icons.access_time, size: 18),
                                label: Text(timeLabel),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isSaving ? null : saveTask,
                  child: isSaving
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(isEditing ? 'Save Changes' : 'Create Task'),
                ),
              ),

              TextButton(
                onPressed: isSaving ? null : () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }
}
