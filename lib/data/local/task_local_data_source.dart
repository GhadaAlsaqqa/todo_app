import 'package:hive/hive.dart';
import '../../domain/models/task.dart';

class TaskLocalDataSource {
  final Box<Task> box;

  TaskLocalDataSource(this.box);

  List<Task> getAll() {
    return box.values.toList();
  }

  Task? getById(int id) {
    return box.get(id);
  }

  Future<void> add(Task task) async {
    await box.put(task.id, task);
  }

  Future<void> update(Task task) async {
    await box.put(task.id, task);
  }

  Future<void> delete(int id) async {
    await box.delete(id);
  }
}
