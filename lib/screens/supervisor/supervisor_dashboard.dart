import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../widgets/app_drawer.dart';
import '../../models/task_model.dart';
import 'assign_task_screen.dart';
import 'reports_screen.dart';
import 'staff_list_screen.dart';
import 'staff_progress_screen.dart';
import 'supervisor_task_approval_screen.dart';

class SupervisorDashboard extends StatelessWidget {
  final String supervisorName;
  const SupervisorDashboard({super.key, required this.supervisorName});

  int _countTasks(
    Iterable<TaskModel> tasks,
    bool Function(TaskModel) predicate,
  ) {
    return tasks.where(predicate).length;
  }

  @override
  Widget build(BuildContext context) {
    final Box<TaskModel> taskBox = Hive.box<TaskModel>('tasks');
    final Box userBox = Hive.box('users');

    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Supervisor Dashboard"),
          backgroundColor: Colors.pinkAccent,
        ),
        drawer: AppDrawer(role: 'supervisor', userName: supervisorName),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ValueListenableBuilder(
            valueListenable: taskBox.listenable(),
            builder: (context, Box<TaskModel> box, _) {
              final allTasks = box.values.toList();
              final supervisorTasks = allTasks
                  .where((t) => t.supervisor == supervisorName)
                  .toList();

              final pendingCount = _countTasks(
                supervisorTasks,
                (t) => t.status == 'pending',
              );
              final waitingApprovalCount = _countTasks(
                supervisorTasks,
                (t) => t.status == 'waiting_approval',
              );
              final approvedCount = _countTasks(
                supervisorTasks,
                (t) => t.status == 'approved',
              );
              final totalTasks =
                  pendingCount + waitingApprovalCount + approvedCount;

              final staffCount = userBox.values
                  .where(
                    (u) =>
                        u is Map &&
                        (u['role']?.toString().toLowerCase() == 'staff'),
                  )
                  .length;

              Widget _smallCard({
                required String title,
                required String subtitle,
                required IconData icon,
                required VoidCallback onTap,
                int? badge,
              }) {
                return GestureDetector(
                  onTap: onTap,
                  child: Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.pinkAccent.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.all(12),
                            child: Icon(icon, color: Colors.white, size: 26),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 6),
                                Text(subtitle,
                                    style: const TextStyle(
                                        color: Colors.black54)),
                              ],
                            ),
                          ),
                          if (badge != null && badge > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 6),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '$badge',
                                style: const TextStyle(
                                  color: Colors.pinkAccent,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              Widget heroCard = Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22)),
                elevation: 6,
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(22.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Assign & Monitor Tasks',
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Pending: $pendingCount  •  Waiting : $waitingApprovalCount  •  Approved: $approvedCount',
                        style: const TextStyle(color: Colors.black54),
                      ),
                      const SizedBox(height: 25),
                      // Animated number counter for approval percentage
                      Center(
                        child: TweenAnimationBuilder(
                          tween: Tween<double>(
                            begin: 0,
                            end: totalTasks == 0
                                ? 0
                                : (approvedCount / totalTasks) * 100,
                          ),
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, _) {
                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${value.toStringAsFixed(0)}%',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 54,
                                    color: Colors.pinkAccent,
                                  ),
                                ),
                                const Text(
                                  'Approved',
                                  style: TextStyle(
                                    fontSize: 20,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AssignTaskScreen(
                                    supervisorName: supervisorName),
                              ),
                            );
                          },
                          icon: const Icon(Icons.add_task),
                          label: const Text('Assign Task'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.pinkAccent,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            textStyle: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    SupervisorTaskApprovalScreen(
                                        supervisorName: supervisorName),
                              ),
                            );
                          },
                          icon: const Icon(Icons.pending_actions),
                          label: const Text('Approval'),
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            side: BorderSide(
                                color: Colors.pinkAccent, width: 2),
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            textStyle: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );

              // Four same-sized cards in a grid
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  heroCard,
                  const SizedBox(height: 18),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 2,
                      childAspectRatio: 1.28,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _smallCard(
                          title: 'Staff Progress',
                          subtitle: 'View completion % per staff',
                          icon: Icons.bar_chart,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => StaffProgressScreen(
                                      supervisorName: supervisorName)),
                            );
                          },
                        ),
                        _smallCard(
                          title: 'Reports',
                          subtitle: 'Generate or view reports',
                          icon: Icons.file_open_outlined,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => ReportsScreen(
                                      supervisorName: supervisorName, userName: '',)),
                            );
                          },
                        ),
                        _smallCard(
                          title: 'Staff List',
                          subtitle: '$staffCount staff members',
                          icon: Icons.people_alt,
                          badge: staffCount,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => StaffListScreen(
                                      supervisorName: supervisorName)),
                            );
                          },
                        ),
                        _smallCard(
                          title: 'Approval',
                          subtitle: '$waitingApprovalCount waiting',
                          icon: Icons.pending_actions,
                          badge: waitingApprovalCount,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      SupervisorTaskApprovalScreen(
                                          supervisorName: supervisorName)),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
