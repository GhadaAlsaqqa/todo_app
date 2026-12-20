import 'dart:math';

import '../models/task.dart';
import '../repositories/task_repository.dart';
import 'notification_scheduler.dart';

class TaskService {
  final TaskRepository repository;
  final NotificationScheduler notifications;

  TaskService(this.repository, this.notifications);

  Future<List<Task>> getAll() {
    return repository.getAll();
  }

  Future<int> _generateId() async {
    final random = Random.secure();
    int id;

    do {
      id = random.nextInt(2147483647);
    } while (await repository.getById(id) != null);

    return id;
  }

  void _validateTitle(String title) {
    if (title.trim().isEmpty) {
      throw ArgumentError('Title cannot be empty');
    }
  }

  void _validateDate(DateTime date) {
    if (!date.isAfter(DateTime.now())) {
      throw ArgumentError('Choose a future reminder time');
    }
  }

  Future<String?> addTask({
    required String title,
    String? description,
    required DateTime scheduledAt,
  }) async {
    _validateTitle(title);
    _validateDate(scheduledAt);

    final task = Task(
      id: await _generateId(),
      title: title.trim(),
      description: description?.trim(),
      scheduledAt: scheduledAt,
    );

    await repository.add(task);

    return _syncReminder(task);
  }

  Future<String?> updateTask(Task task) async {
    _validateTitle(task.title);

    final oldTask = await repository.getById(task.id);

    if (oldTask == null) {
      throw StateError('Task not found');
    }

    if (!task.scheduledAt.isAtSameMomentAs(oldTask.scheduledAt)) {
      _validateDate(task.scheduledAt);
    }

    await repository.update(task);

    return _syncReminder(task);
  }

  Future<String?> deleteTask(int id) async {
    await repository.delete(id);

    try {
      await notifications.cancel(id);
      return null;
    } catch (_) {
      return 'Task deleted, but reminder cancellation failed.';
    }
  }

  Future<String?> setCompleted(Task task, bool completed) async {
    final updatedTask = task.copyWith(isCompleted: completed);

    await repository.update(updatedTask);

    return _syncReminder(updatedTask);
  }

  Future<String?> _syncReminder(Task task) async {
    try {
      await notifications.cancel(task.id);

      if (!task.isCompleted && task.scheduledAt.isAfter(DateTime.now())) {
        return await notifications.schedule(task);
      }

      return null;
    } catch (_) {
      return 'Task saved, but reminder could not be updated.';
    }
  }
}
