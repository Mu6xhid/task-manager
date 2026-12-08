import 'package:flutter/material.dart';

import '../controllers/task_controller.dart';
import 'today_tasks_view.dart';
import 'task_list_view.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  static const Color backgroundColor = Color(0xFFFFF7F2);
  static const Color primaryColor = Color(0xFFFFA64D);
  static const Color darkColor = Color(0xFF142943);
  static const Color todoColor = Color(0xFFEF535B);
  static const Color progressColor = Color(0xFFFFAA3D);
  static const Color doneColor = Color(0xFF3488F5);
  static const Color tealColor = Color(0xFF00A99D);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 32),

                    AnimatedBuilder(
                      animation: TaskController.instance,
                      builder: (context, child) {
                        return _buildMyTasks(context);
                      },
                    ),

                    const SizedBox(height: 38),

                    _buildActiveTasks(),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // PROFILE HEADER

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      height: 205,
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
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.menu, size: 28, color: darkColor),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.search, size: 28, color: darkColor),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: const CircleAvatar(
                  radius: 35,
                  backgroundColor: Color(0xFFFFE8D4),
                  child: Icon(Icons.person, size: 42, color: Color(0xFFAD704A)),
                ),
              ),

              const SizedBox(width: 14),

              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Murshid',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: darkColor,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Flutter Developer',
                      style: TextStyle(fontSize: 15, color: Color(0xFF674B2C)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // MY TASKS SECTION

  Widget _buildMyTasks(BuildContext context) {
    final controller = TaskController.instance;

    return Column(
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'My Tasks',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  color: darkColor,
                ),
              ),
            ),

            // Calendar Button
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const TodayTasksView(),
                  ),
                );
              },
              child: Container(
                height: 65,
                width: 65,
                decoration: BoxDecoration(
                  color: tealColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: tealColor.withValues(alpha: 0.20),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.calendar_month_rounded,
                  size: 32,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        _buildStatusRow(
          context: context,
          title: 'To Do',
          count: controller.getTaskCount('To Do'),
          color: todoColor,
          icon: Icons.check,
        ),

        _buildStatusRow(
          context: context,
          title: 'In Progress',
          count: controller.getTaskCount('In Progress'),
          color: progressColor,
          icon: Icons.play_arrow,
        ),

        _buildStatusRow(
          context: context,
          title: 'Done',
          count: controller.getTaskCount('Done'),
          color: doneColor,
          icon: Icons.check,
        ),
      ],
    );
  }

  Widget _buildStatusRow({
    required BuildContext context,
    required String title,
    required int count,
    required Color color,
    required IconData icon,
  }) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => TaskListView(status: title)),
        );
      },
      borderRadius: BorderRadius.circular(15),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              height: 64,
              width: 64,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Icon(icon, color: Colors.white, size: 34),
            ),

            const SizedBox(width: 20),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: darkColor,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '$count tasks',
                    style: const TextStyle(
                      fontSize: 17,
                      color: Color(0xFF626B75),
                    ),
                  ),
                ],
              ),
            ),

            const Icon(Icons.chevron_right, size: 32, color: Color(0xFF66717D)),
          ],
        ),
      ),
    );
  }

  // ACTIVE TASKS SECTION

  Widget _buildActiveTasks() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Active Tasks',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.bold,
            color: darkColor,
          ),
        ),

        const SizedBox(height: 20),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _buildProgressCard(
                title: 'Finish UI design',
                category: 'Work',
                completed: 3,
                total: 4,
                progress: 0.75,
                color: const Color(0xFF00A99D),
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: _buildProgressCard(
                title: 'Prepare report',
                category: 'Work',
                completed: 2,
                total: 4,
                progress: 0.50,
                color: const Color(0xFFED5360),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildProgressCard({
    required String title,
    required String category,
    required int completed,
    required int total,
    required double progress,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 22),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.15),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(
            height: 125,
            width: 125,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: 125,
                  width: 125,
                  child: CircularProgressIndicator(
                    value: 1,
                    strokeWidth: 9,
                    backgroundColor: Colors.transparent,
                    valueColor: AlwaysStoppedAnimation(
                      Colors.white.withValues(alpha: 0.30),
                    ),
                  ),
                ),

                SizedBox(
                  height: 125,
                  width: 125,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 9,
                    strokeCap: StrokeCap.round,
                    backgroundColor: Colors.transparent,
                    valueColor: const AlwaysStoppedAnimation(Colors.white),
                  ),
                ),

                Text(
                  '${(progress * 100).toInt()}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 17),

          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 9),

          Text(
            '$category • $completed of $total',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }
}

// CUSTOM CURVED HEADER

class HeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    path.lineTo(0, size.height - 65);

    path.quadraticBezierTo(
      size.width * 0.05,
      size.height - 5,
      size.width * 0.5,
      size.height - 5,
    );

    path.quadraticBezierTo(
      size.width * 0.95,
      size.height - 5,
      size.width,
      size.height - 65,
    );

    path.lineTo(size.width, 0);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    return false;
  }
}
