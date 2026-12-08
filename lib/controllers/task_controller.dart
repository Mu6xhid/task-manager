import 'package:flutter/material.dart';
import 'package:hive_ce/hive.dart';

import '../models/task_model.dart';

class TaskController extends ChangeNotifier {
  static final TaskController instance = TaskController._();

  static const String tasksBoxName = 'tasks';

  TaskController._();

  // Access the Hive tasks box opened in main.dart, or null if not yet opened.
  Box<TaskModel>? get _openTaskBox =>
      Hive.isBoxOpen(tasksBoxName) ? Hive.box<TaskModel>(tasksBoxName) : null;

  // Get all tasks.
  List<TaskModel> get tasks {
    final box = _openTaskBox;
    if (box == null) return const [];
    return List.unmodifiable(box.values);
  }

  // Get tasks belonging to the selected calendar date.
  List<TaskModel> getTasksByDate(DateTime date) {
    final box = _openTaskBox;
    if (box == null) return [];
    return box.values.where((task) {
      return task.date.year == date.year &&
          task.date.month == date.month &&
          task.date.day == date.day;
    }).toList();
  }

  // Get tasks by status.
  List<TaskModel> getTasksByStatus(String status) {
    final box = _openTaskBox;
    if (box == null) return [];
    return box.values.where((task) => task.status == status).toList();
  }

  // Get count by status.
  int getTaskCount(String status) {
    final box = _openTaskBox;
    if (box == null) return 0;
    return box.values.where((task) => task.status == status).length;
  }

  // Add task.
  Future<void> addTask(TaskModel task) async {
    final box = _openTaskBox;
    if (box == null) {
      debugPrint('Cannot add task: Hive box "$tasksBoxName" is not open.');
      return;
    }

    try {
      final writeFuture = box.put(task.id, task);
      notifyListeners();
      await writeFuture;
    } catch (error, stackTrace) {
      debugPrint('Failed to add task ${task.id}: $error\n$stackTrace');
      notifyListeners();
    }
  }

  // Update task.
  Future<void> updateTask(TaskModel updatedTask) async {
    final box = _openTaskBox;
    if (box == null) {
      debugPrint('Cannot update task: Hive box "$tasksBoxName" is not open.');
      return;
    }

    if (box.containsKey(updatedTask.id)) {
      try {
        final writeFuture = box.put(updatedTask.id, updatedTask);
        notifyListeners();
        await writeFuture;
      } catch (error, stackTrace) {
        debugPrint(
          'Failed to update task ${updatedTask.id}: $error\n$stackTrace',
        );
        notifyListeners();
      }
    }
  }

  // Update task status.
  Future<void> updateTaskStatus(String id, String status) async {
    final box = _openTaskBox;
    if (box == null) {
      debugPrint(
        'Cannot update task status: Hive box "$tasksBoxName" is not open.',
      );
      return;
    }

    final task = box.get(id);

    if (task != null) {
      final previousStatus = task.status;
      task.status = status;
      try {
        final writeFuture = box.put(id, task);
        notifyListeners();
        await writeFuture;
      } catch (error, stackTrace) {
        task.status = previousStatus;
        debugPrint('Failed to update status for task $id: $error\n$stackTrace');
        notifyListeners();
      }
    }
  }

  // Delete task.
  Future<void> deleteTask(String id) async {
    final box = _openTaskBox;
    if (box == null) {
      debugPrint('Cannot delete task: Hive box "$tasksBoxName" is not open.');
      return;
    }

    if (box.containsKey(id)) {
      try {
        final deleteFuture = box.delete(id);
        notifyListeners();
        await deleteFuture;
      } catch (error, stackTrace) {
        debugPrint('Failed to delete task $id: $error\n$stackTrace');
        notifyListeners();
      }
    }
  }

  // Clear all tasks.
  Future<void> clearTasks() async {
    final box = _openTaskBox;
    if (box == null) {
      debugPrint('Cannot clear tasks: Hive box "$tasksBoxName" is not open.');
      return;
    }

    try {
      final clearFuture = box.clear();
      notifyListeners();
      await clearFuture;
    } catch (error, stackTrace) {
      debugPrint('Failed to clear tasks: $error\n$stackTrace');
      notifyListeners();
    }
  }
}
