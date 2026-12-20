import '../../domain/models/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../local/task_local_data_source.dart';

class TaskRepositoryImpl implements TaskRepository {
  final TaskLocalDataSource localDataSource;

  TaskRepositoryImpl(this.localDataSource);

  @override
  Future<List<Task>> getAll() async {
    return localDataSource.getAll();
  }

  @override
  Future<Task?> getById(int id) async {
    return localDataSource.getById(id);
  }

  @override
  Future<void> add(Task task) async {
    await localDataSource.add(task);
  }

  @override
  Future<void> update(Task task) async {
    await localDataSource.update(task);
  }

  @override
  Future<void> delete(int id) async {
    await localDataSource.delete(id);
  }
}
