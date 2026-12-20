import 'package:flutter/material.dart';
import '../../domain/logic/task_service.dart';
import 'tasks_screen.dart';
class WelcomeScreen extends StatelessWidget {
  final TaskService taskService;

  const WelcomeScreen({
    super.key,
    required this.taskService,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Spacer(flex: 1,),

                Image.network(
                  "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTGHLK2M6p0R-4G0sjWvlPT-2WnjkR8cAgS7F3592cESg&s=10",
                  width: 300,
                  height: 300,
                  fit: BoxFit.contain,
                ),
                Text(
                  "Do-Todo",
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                SizedBox(height: 10),
                Text(
                  "Manage your tasks and stay productive",
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Spacer(flex: 2,),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(onPressed: () {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (context) => TasksScreen(
        taskService: taskService,
      ),
    ),
  );
},
                              
                    child: Text("Get Started"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
