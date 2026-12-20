import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'domain/models/task.dart';
import 'domain/logic/task_service.dart';

import 'data/local/task_adapter.dart';
import 'data/local/task_local_data_source.dart';
import 'data/repositories/task_repository_impl.dart';
import 'data/services/notification_service.dart';

import 'presentation/screens/welcome_screen.dart';
import 'presentation/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  Hive.registerAdapter(TaskAdapter());

  final box = await Hive.openBox<Task>('tasks');

  final localDataSource = TaskLocalDataSource(box);

  final repository = TaskRepositoryImpl(localDataSource);

  final notificationService = NotificationService(
    FlutterLocalNotificationsPlugin(),
  );

  try {
    await notificationService.initialize();
  } catch (e) {
    debugPrint('Notification initialization failed: $e');
  }

  final taskService = TaskService(repository, notificationService);

  runApp(MyApp(taskService: taskService));
}

class MyApp extends StatelessWidget {
  final TaskService taskService;

  const MyApp({super.key, required this.taskService});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: WelcomeScreen(taskService: taskService),
    );
  }
}
