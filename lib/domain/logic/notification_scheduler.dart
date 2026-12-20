import '../models/task.dart';

abstract class NotificationScheduler {
  Future<String?> schedule(Task task);

  Future<void> cancel(int id);
}