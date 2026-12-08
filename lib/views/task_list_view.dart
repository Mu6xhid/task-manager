import 'package:flutter/material.dart';

import '../controllers/task_controller.dart';
import '../models/task_model.dart';

class TaskListView extends StatefulWidget {
  final String status;

  const TaskListView({super.key, required this.status});

  @override
  State<TaskListView> createState() => _TaskListViewState();
}

class _TaskListViewState extends State<TaskListView> {
  static const Color backgroundColor = Color(0xFFFFF7F2);
  static const Color darkColor = Color(0xFF142943);
  static const Color todoColor = Color(0xFFEF535B);
  static const Color progressColor = Color(0xFFFFAA3D);
  static const Color doneColor = Color(0xFF3488F5);

  final List<String> statusOptions = ['To Do', 'In Progress', 'Done'];

  Color getStatusColor(String status) {
    switch (status) {
      case 'To Do':
        return todoColor;
      case 'In Progress':
        return progressColor;
      case 'Done':
        return doneColor;
      default:
        return Colors.grey;
    }
  }

  Color getStatusBackgroundColor(String status) {
    switch (status) {
      case 'To Do':
        return const Color(0xFFFFDCDD);
      case 'In Progress':
        return const Color(0xFFFFE5C5);
      case 'Done':
        return const Color(0xFFDCE9FF);
      default:
        return Colors.grey.shade200;
    }
  }

  Color getCategoryColor(String category) {
    switch (category) {
      case 'Sport App':
        return const Color(0xFFFFE1C5);
      case 'Medical App':
        return const Color(0xFFE9DFFF);
      case 'Rent App':
        return const Color(0xFFDCE8FF);
      case 'Notes':
        return const Color(0xFFD2F1DF);
      case 'Gaming Platform App':
        return const Color(0xFFEAEAEA);
      default:
        return const Color(0xFFEAEAEA);
    }
  }

  // EDIT TASK
  Future<void> _editTask(TaskModel task) async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) {
        return _EditTaskDialog(
          title: task.title,
          description: task.description,
        );
      },
    );

    if (result == null || !mounted) return;

    task.title = result['title']!;
    task.description = result['description']!;

    TaskController.instance.updateTask(task);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Task updated successfully')));
  }

  // DELETE TASK
  Future<void> _deleteTask(TaskModel task) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: const Text(
            'Delete Task?',
            style: TextStyle(color: darkColor, fontWeight: FontWeight.bold),
          ),
          content: Text('Are you sure you want to delete "${task.title}"?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (confirm == true && mounted) {
      TaskController.instance.deleteTask(task.id);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task deleted successfully')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: TaskController.instance,
      builder: (context, child) {
        final filteredTasks = TaskController.instance.getTasksByStatus(
          widget.status,
        );

        return Scaffold(
          backgroundColor: backgroundColor,
          body: SafeArea(
            child: Column(
              children: [
                // HEADER
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(12, 8, 20, 22),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFFFB65D), Color(0xFFFFA34B)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.arrow_back,
                          color: darkColor,
                          size: 27,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          '${widget.status} Tasks',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: darkColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          '${filteredTasks.length} tasks',
                          style: const TextStyle(
                            fontSize: 15,
                            color: Color(0xFF674B2C),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // TASK LIST
                Expanded(
                  child: filteredTasks.isEmpty
                      ? const Center(
                          child: Text(
                            'No tasks found',
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                          itemCount: filteredTasks.length,
                          itemBuilder: (context, index) {
                            final task = filteredTasks[index];

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: darkColor.withValues(alpha: 0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // TITLE AND STATUS DROPDOWN
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          task.title,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: darkColor,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),

                                      // STATUS POPUP
                                      PopupMenuButton<String>(
                                        tooltip: 'Change task status',
                                        padding: EdgeInsets.zero,
                                        offset: const Offset(0, 40),
                                        color: Colors.white,
                                        elevation: 5,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                        ),
                                        onSelected: (newStatus) {
                                          TaskController.instance
                                              .updateTaskStatus(
                                                task.id,
                                                newStatus,
                                              );
                                        },
                                        itemBuilder: (context) {
                                          return statusOptions.map((status) {
                                            return PopupMenuItem<String>(
                                              value: status,
                                              height: 42,
                                              padding: EdgeInsets.zero,
                                              child: Container(
                                                width: 150,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                      vertical: 9,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color:
                                                      getStatusBackgroundColor(
                                                        status,
                                                      ),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Row(
                                                  children: [
                                                    Container(
                                                      width: 9,
                                                      height: 9,
                                                      decoration: BoxDecoration(
                                                        color: getStatusColor(
                                                          status,
                                                        ),
                                                        shape: BoxShape.circle,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 9),
                                                    Text(
                                                      status,
                                                      style: const TextStyle(
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: darkColor,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          }).toList();
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 9,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: getStatusBackgroundColor(
                                              task.status,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                task.status,
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w600,
                                                  color: darkColor,
                                                ),
                                              ),
                                              const SizedBox(width: 3),
                                              const Icon(
                                                Icons.keyboard_arrow_down,
                                                size: 18,
                                                color: darkColor,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 5),

                                  // DESCRIPTION
                                  Text(
                                    task.description.isEmpty
                                        ? 'No description'
                                        : task.description,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF606873),
                                    ),
                                  ),

                                  const SizedBox(height: 9),

                                  // CATEGORY AND ACTIONS
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 11,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: getCategoryColor(
                                            task.category,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: Text(
                                          task.category,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: darkColor,
                                          ),
                                        ),
                                      ),

                                      const Spacer(),

                                      // EDIT BUTTON
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        onPressed: () => _editTask(task),
                                        icon: const Icon(
                                          Icons.edit,
                                          color: darkColor,
                                          size: 21,
                                        ),
                                      ),

                                      // DELETE BUTTON
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        onPressed: () => _deleteTask(task),
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: Colors.red,
                                          size: 22,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// SEPARATE EDIT DIALOG
class _EditTaskDialog extends StatefulWidget {
  final String title;
  final String description;

  const _EditTaskDialog({required this.title, required this.description});

  @override
  State<_EditTaskDialog> createState() => _EditTaskDialogState();
}

class _EditTaskDialogState extends State<_EditTaskDialog> {
  late final TextEditingController titleController;
  late final TextEditingController descriptionController;

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(text: widget.title);
    descriptionController = TextEditingController(text: widget.description);
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: const Text(
        'Edit Task',
        style: TextStyle(color: Color(0xFF142943), fontWeight: FontWeight.bold),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: titleController,
            decoration: InputDecoration(
              labelText: 'Task Title',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: descriptionController,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: 'Description',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF3488F5),
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            if (titleController.text.trim().isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Task title cannot be empty')),
              );
              return;
            }

            Navigator.pop(context, {
              'title': titleController.text.trim(),
              'description': descriptionController.text.trim(),
            });
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
