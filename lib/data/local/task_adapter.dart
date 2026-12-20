import 'package:hive/hive.dart';
import '../../domain/models/task.dart';

class TaskAdapter extends TypeAdapter<Task> {
  @override
  final int typeId = 0;

  @override
  void write(BinaryWriter writer, Task obj) {
    writer.write(obj.id);
    writer.write(obj.title);
    writer.write(obj.description);
    writer.write(obj.scheduledAt);
    writer.write(obj.isCompleted);
  }

  @override
  Task read(BinaryReader reader) {
    return Task(
      id: reader.read() as int,
      title: reader.read() as String,
      description: reader.read() as String?,
      scheduledAt: reader.read() as DateTime,
      isCompleted: reader.read() as bool,
    );
  }
}