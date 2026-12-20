import 'package:todo_app/domain/models/task.dart';

abstract class TaskRepository {
  Future<List<Task>> getAll();
  Future<Task?> getById(int id);
  Future<void> add(Task task);
  Future<void> update(Task task);
  Future<void> delete(int id);
}
