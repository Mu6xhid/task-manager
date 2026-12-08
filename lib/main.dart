import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import 'adapters/time_of_day_adapter.dart';
import 'controllers/task_controller.dart';
import 'models/task_model.dart';
import 'views/dashboard_view.dart';

/// Registers all Hive type adapters required by the application once.
void registerHiveAdapters() {
  final taskAdapter = TaskModelAdapter();
  if (!Hive.isAdapterRegistered(taskAdapter.typeId)) {
    Hive.registerAdapter<TaskModel>(taskAdapter);
  }

  final timeAdapter = TimeOfDayAdapter();
  if (!Hive.isAdapterRegistered(timeAdapter.typeId)) {
    // Override hive_ce_flutter's built-in TimeOfDayAdapter (typeId 201) so
    // the app consistently uses the project's typeId 1 adapter.
    Hive.registerAdapter<TimeOfDay>(timeAdapter, override: true);
  }
}

/// Initializes Hive local storage and opens the tasks box before app launch.
Future<void> initializeHiveStorage() async {
  await Hive.initFlutter();
  registerHiveAdapters();

  if (!Hive.isBoxOpen(TaskController.tasksBoxName)) {
    await Hive.openBox<TaskModel>(TaskController.tasksBoxName);
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  String? storageError;
  try {
    await initializeHiveStorage();
  } catch (error, stackTrace) {
    debugPrint('Failed to initialize Hive storage: $error\n$stackTrace');
    storageError = error.toString();
  }

  runApp(TaskManagerApp(storageError: storageError));
}

class TaskManagerApp extends StatelessWidget {
  final String? storageError;

  const TaskManagerApp({super.key, this.storageError});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Task Manager',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFFF8F3),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFF8A50)),
      ),
      home: storageError == null
          ? const DashboardView()
          : _StorageErrorView(error: storageError!),
    );
  }
}

class _StorageErrorView extends StatelessWidget {
  final String error;

  const _StorageErrorView({required this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Unable to open local task storage.\n$error',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
