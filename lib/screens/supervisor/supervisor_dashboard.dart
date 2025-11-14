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

  int _countTasks(Iterable<TaskModel> tasks, bool Function(TaskModel) predicate) {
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
              final supervisorTasks = allTasks.where((t) => t.supervisor == supervisorName).toList();

              final pendingCount = _countTasks(supervisorTasks, (t) => t.status == 'pending');
              final waitingApprovalCount = _countTasks(supervisorTasks, (t) => t.status == 'waiting_approval');
              final approvedCount = _countTasks(supervisorTasks, (t) => t.status == 'approved');

              final staffCount = userBox.values
                  .where((u) => u is Map && (u['role']?.toString().toLowerCase() == 'staff'))
                  .length;

              // Small tile/card helper
              Widget _smallCard({
                required String title,
                required String subtitle,
                required IconData icon,
                required VoidCallback onTap,
                int? badge,
              }) {
                return Expanded(
                  child: GestureDetector(
                    onTap: onTap,
                    child: Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 6),
                                  Text(subtitle, style: const TextStyle(color: Colors.black54)),
                                ],
                              ),
                            ),
                            if (badge != null && badge > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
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
                  ),
                );
              }

              // Hero card
              Widget heroCard = Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 6,
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(18.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Assign & Monitor Tasks',
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Pending: $pendingCount  •  Waiting : $waitingApprovalCount  •  Approved: $approvedCount',
                              style: const TextStyle(color: Colors.black54),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                ElevatedButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => AssignTaskScreen(supervisorName: supervisorName),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.add_task),
                                  label: const Text('Assign Task'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.pinkAccent,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                OutlinedButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => SupervisorTaskApprovalScreen(supervisorName: supervisorName),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.pending_actions),
                                  label: const Text('Approval'),
                                  style: OutlinedButton.styleFrom(
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 130,
                        height: 130,
                        padding: const EdgeInsets.all(8),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 130,
                              height: 130,
                              child: CircularProgressIndicator(
                                value: (approvedCount + waitingApprovalCount + pendingCount) == 0
                                    ? 0
                                    : approvedCount / (approvedCount + waitingApprovalCount + pendingCount),
                                strokeWidth: 10,
                                backgroundColor: Colors.pinkAccent.shade100.withOpacity(0.3),
                                color: Colors.pinkAccent,
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${(approvedCount == 0 && pendingCount == 0 && waitingApprovalCount == 0) ? 0 : ((approvedCount / (approvedCount + waitingApprovalCount + pendingCount)) * 100).toStringAsFixed(0)}%',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                                ),
                                const SizedBox(height: 4),
                                const Text('Approved', style: TextStyle(fontSize: 12, color: Colors.black54)),
                              ],
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );

              // Two-column layout with equal-sized small cards
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  heroCard,
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _smallCard(
                        title: 'Staff Progress',
                        subtitle: 'View completion % per staff',
                        icon: Icons.bar_chart,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => StaffProgressScreen(supervisorName: supervisorName)),
                          );
                        },
                      ),
                      const SizedBox(width: 12),
                      _smallCard(
                        title: 'Reports',
                        subtitle: 'Generate or view reports',
                        icon: Icons.file_open_outlined,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => ReportsScreen(supervisorName: supervisorName)),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _smallCard(
                        title: 'Staff List',
                        subtitle: '$staffCount staff members',
                        icon: Icons.people_alt,
                        badge: staffCount,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => StaffListScreen(supervisorName: supervisorName)),
                          );
                        },
                      ),
                      const SizedBox(width: 12),
                      _smallCard(
                        title: 'Approval',
                        subtitle: '$waitingApprovalCount waiting',
                        icon: Icons.pending_actions,
                        badge: waitingApprovalCount,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => SupervisorTaskApprovalScreen(supervisorName: supervisorName)),
                          );
                        },
                      ),
                    ],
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
