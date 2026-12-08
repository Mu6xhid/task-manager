import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:task_manager_new/adapters/time_of_day_adapter.dart';
import 'package:task_manager_new/controllers/task_controller.dart';
import 'package:task_manager_new/main.dart';
import 'package:task_manager_new/models/task_model.dart';
import 'package:task_manager_new/views/today_tasks_view.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('task_manager_hive_test_');
    Hive.init(tempDir.path);
    registerHiveAdapters();
    await Hive.openBox<TaskModel>(TaskController.tasksBoxName);
  });

  tearDown(() async {
    await Hive.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('Hive Adapters & Persistence', () {
    test('registers adapters safely without duplicate registration error', () {
      expect(Hive.isAdapterRegistered(TaskModelAdapter().typeId), isTrue);
      expect(Hive.isAdapterRegistered(TimeOfDayAdapter().typeId), isTrue);

      // Calling again must be a no-op and not throw HiveError.
      expect(() => registerHiveAdapters(), returnsNormally);
    });

    test('persists TaskModel and TimeOfDay across Hive close and reopen', () async {
      final controller = TaskController.instance;
      final today = DateUtils.dateOnly(DateTime.now());

      final task2am = TaskModel(
        id: 'task-2am',
        title: 'Night Deployment',
        description: 'Run 2 AM maintenance check',
        date: today,
        startTime: const TimeOfDay(hour: 2, minute: 0),
        endTime: const TimeOfDay(hour: 3, minute: 30),
        category: 'Sport App',
        status: 'To Do',
      );

      final taskOther = TaskModel(
        id: 'task-other',
        title: 'Morning Standup',
        description: 'Daily sync',
        date: today.add(const Duration(days: 1)),
        startTime: const TimeOfDay(hour: 9, minute: 15),
        endTime: const TimeOfDay(hour: 9, minute: 45),
        category: 'Notes',
        status: 'In Progress',
      );

      await controller.addTask(task2am);
      await controller.addTask(taskOther);

      expect(controller.tasks.length, 2);
      expect(controller.getTaskCount('To Do'), 1);
      expect(controller.getTaskCount('In Progress'), 1);
      expect(controller.getTaskCount('Done'), 0);
      expect(controller.getTasksByDate(today).length, 1);

      // Simulate app restart: close Hive completely and reopen from disk.
      await Hive.close();
      Hive.init(tempDir.path);
      registerHiveAdapters();
      await Hive.openBox<TaskModel>(TaskController.tasksBoxName);

      final reloaded = controller.tasks;
      expect(reloaded.length, 2);

      final reloaded2am = reloaded.firstWhere((t) => t.id == 'task-2am');
      expect(reloaded2am.title, 'Night Deployment');
      expect(reloaded2am.description, 'Run 2 AM maintenance check');
      expect(reloaded2am.date.year, today.year);
      expect(reloaded2am.date.month, today.month);
      expect(reloaded2am.date.day, today.day);
      expect(reloaded2am.startTime, const TimeOfDay(hour: 2, minute: 0));
      expect(reloaded2am.endTime, const TimeOfDay(hour: 3, minute: 30));
      expect(reloaded2am.category, 'Sport App');
      expect(reloaded2am.status, 'To Do');
    });

    test('persists edits, status changes, and deletions across restart', () async {
      final controller = TaskController.instance;
      final today = DateUtils.dateOnly(DateTime.now());

      final first = TaskModel(
        id: '1',
        title: 'Initial Title',
        description: 'Initial Desc',
        date: today,
        startTime: const TimeOfDay(hour: 10, minute: 0),
        endTime: const TimeOfDay(hour: 11, minute: 0),
        category: 'Notes',
        status: 'To Do',
      );
      final second = TaskModel(
        id: '2',
        title: 'To Delete',
        description: 'Will be deleted',
        date: today,
        startTime: const TimeOfDay(hour: 14, minute: 0),
        endTime: const TimeOfDay(hour: 15, minute: 0),
        category: 'Rent App',
        status: 'To Do',
      );

      await controller.addTask(first);
      await controller.addTask(second);

      // Edit first task.
      first.title = 'Updated Title';
      first.description = 'Updated Desc';
      await controller.updateTask(first);

      // Change status.
      await controller.updateTaskStatus('1', 'Done');

      // Delete second task.
      await controller.deleteTask('2');

      expect(controller.getTaskCount('To Do'), 0);
      expect(controller.getTaskCount('Done'), 1);

      // Simulate restart.
      await Hive.close();
      Hive.init(tempDir.path);
      registerHiveAdapters();
      await Hive.openBox<TaskModel>(TaskController.tasksBoxName);

      expect(controller.tasks.length, 1);
      final remaining = controller.tasks.first;
      expect(remaining.id, '1');
      expect(remaining.title, 'Updated Title');
      expect(remaining.description, 'Updated Desc');
      expect(remaining.status, 'Done');
    });
  });

  group('UI & Timeline Integration', () {
    testWidgets('displays persisted 2:00 AM task in 2:00 AM timeline slot and updates dashboard counts', (
      WidgetTester tester,
    ) async {
      final controller = TaskController.instance;
      final today = DateUtils.dateOnly(DateTime.now());

      await controller.addTask(
        TaskModel(
          id: 'ui-2am',
          title: 'Early Bird 2AM Task',
          description: 'Verify 2 AM slot',
          date: today,
          startTime: const TimeOfDay(hour: 2, minute: 0),
          endTime: const TimeOfDay(hour: 3, minute: 0),
          category: 'Medical App',
          status: 'To Do',
        ),
      );

      await tester.pumpWidget(const TaskManagerApp());
      await tester.pumpAndSettle();

      // Dashboard shows 1 task under To Do.
      expect(find.text('1 tasks'), findsOneWidget);

      // Navigate to Today Tasks via calendar icon button.
      await tester.tap(find.byIcon(Icons.calendar_month_rounded));
      await tester.pumpAndSettle();

      expect(find.byType(TodayTasksView), findsOneWidget);
      expect(find.text('2:00 AM'), findsOneWidget);

      // Scroll down to 2:00 AM slot (near bottom of 5 AM - 4 AM timeline).
      await tester.scrollUntilVisible(
        find.text('Early Bird 2AM Task'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(find.text('Early Bird 2AM Task'), findsOneWidget);

      // Verify the 2:00 AM label and task card share the same hour slot row.
      final timeLabelRect = tester.getRect(find.text('2:00 AM'));
      final taskTitleRect = tester.getRect(find.text('Early Bird 2AM Task'));
      expect(
        (taskTitleRect.top - timeLabelRect.top).abs(),
        lessThan(40),
      );
    });
  });
}

