import 'package:flutter/material.dart';

import '../controllers/task_controller.dart';
import '../models/task_model.dart';
import 'create_task_view.dart';

class TodayTasksView extends StatefulWidget {
  const TodayTasksView({super.key});

  @override
  State<TodayTasksView> createState() => _TodayTasksViewState();
}

class _TodayTasksViewState extends State<TodayTasksView> {
  static const Color backgroundColor = Color(0xFFFFF7F2);
  static const Color primaryColor = Color(0xFFFFA34B);
  static const Color darkColor = Color(0xFF142943);
  static const Color tealColor = Color(0xFF00A99D);

  DateTime selectedDate = DateUtils.dateOnly(DateTime.now());

  String get selectedDateHeading {
    final today = DateUtils.dateOnly(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));
    final tomorrow = today.add(const Duration(days: 1));

    if (DateUtils.isSameDay(selectedDate, today)) {
      return 'Today';
    } else if (DateUtils.isSameDay(selectedDate, tomorrow)) {
      return 'Tomorrow';
    } else if (DateUtils.isSameDay(selectedDate, yesterday)) {
      return 'Yesterday';
    }

    return _fullWeekdayName(selectedDate.weekday);
  }

  List<TaskModel> get selectedDateTasks {
    final tasks = TaskController.instance.getTasksByDate(selectedDate);

    tasks.sort((a, b) {
      final aHour = (a.startTime.hour - 5 + 24) % 24;
      final bHour = (b.startTime.hour - 5 + 24) % 24;

      final aMinutes = aHour * 60 + a.startTime.minute;
      final bMinutes = bHour * 60 + b.startTime.minute;

      return aMinutes.compareTo(bMinutes);
    });

    return tasks;
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'To Do':
        return const Color(0xFFEF535B);
      case 'In Progress':
        return const Color(0xFFFFAA3D);
      case 'Done':
        return const Color(0xFF3488F5);
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 22),
                    const Text(
                      'Productive Day, One Task at a Time',
                      style: TextStyle(fontSize: 14, color: Color(0xFF7B8490)),
                    ),
                    const SizedBox(height: 24),
                    _buildCalendar(),
                    const SizedBox(height: 24),
                    AnimatedBuilder(
                      animation: TaskController.instance,
                      builder: (context, child) {
                        return _buildTimeline();
                      },
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: const BoxDecoration(
        color: Color(0xFFFFB65D),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(25),
          bottomRight: Radius.circular(25),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_ios_new, color: darkColor),
          ),
          Expanded(
            child: Text(
              selectedDateHeading,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: darkColor,
              ),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CreateTaskView()),
              );
            },
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add Task'),
            style: ElevatedButton.styleFrom(
              backgroundColor: tealColor,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar() {
    final firstDay = selectedDate.subtract(const Duration(days: 3));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${_monthName(selectedDate.month)} ${selectedDate.year}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: darkColor,
              ),
            ),
            IconButton(
              onPressed: _openDatePicker,
              icon: const Icon(Icons.calendar_month, color: tealColor),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: List.generate(7, (index) {
            final date = DateUtils.dateOnly(
              firstDay.add(Duration(days: index)),
            );

            final isSelected = DateUtils.isSameDay(date, selectedDate);

            final isToday = DateUtils.isSameDay(date, DateTime.now());

            return Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    selectedDate = date;
                  });
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? primaryColor : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: isToday && !isSelected
                        ? Border.all(color: primaryColor, width: 1.5)
                        : null,
                  ),
                  child: Column(
                    children: [
                      Text(
                        _weekdayName(date.weekday),
                        style: TextStyle(
                          fontSize: 10,
                          color: isSelected ? Colors.white : Colors.grey,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 9),
                      Text(
                        '${date.day}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : darkColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Future<void> _openDatePicker() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null && mounted) {
      setState(() {
        selectedDate = DateUtils.dateOnly(picked);
      });
    }
  }

  Widget _buildTimeline() {
    final tasks = selectedDateTasks;

    return Column(
      children: List.generate(24, (index) {
        // Start at 5 AM, then continue through midnight until 4 AM.
        final hour = (index + 5) % 24;

        final hourTasks = tasks.where((task) {
          return task.startTime.hour == hour;
        }).toList();

        return _buildHourSlot(hour, hourTasks);
      }),
    );
  }

  Widget _buildHourSlot(int hour, List<TaskModel> hourTasks) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 75,
            child: Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(
                _formatHour(hour),
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          SizedBox(
            width: 18,
            child: Column(
              children: [
                Container(
                  height: 10,
                  width: 10,
                  decoration: const BoxDecoration(
                    color: primaryColor,
                    shape: BoxShape.circle,
                  ),
                ),
                Expanded(
                  child: Container(width: 2, color: const Color(0xFFFFDFC5)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: hourTasks.isNotEmpty
                  ? Column(children: hourTasks.map(_buildTaskCard).toList())
                  : Container(
                      height: 48,
                      alignment: Alignment.centerLeft,
                      child: Container(
                        height: 1,
                        color: const Color(0xFFFFDFC5),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(TaskModel task) {
    final color = getStatusColor(task.status);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            task.title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: darkColor,
            ),
          ),
          if (task.description.isNotEmpty) ...[
            const SizedBox(height: 5),
            Text(
              task.description,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.access_time, size: 13, color: color),
              const SizedBox(width: 4),
              Text(
                '${task.startTime.format(context)} - ${task.endTime.format(context)}',
                style: TextStyle(
                  fontSize: 11,
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  task.status,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            task.category,
            style: const TextStyle(fontSize: 10, color: Colors.black45),
          ),
        ],
      ),
    );
  }

  String _formatHour(int hour) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;

    return '$displayHour:00 $period';
  }

  String _weekdayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return days[weekday - 1];
  }

  String _fullWeekdayName(int weekday) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    return days[weekday - 1];
  }

  String _monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return months[month - 1];
  }
}
