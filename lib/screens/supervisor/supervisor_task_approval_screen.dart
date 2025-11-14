import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import '../../models/task_model.dart';
import '../../screens/supervisor/supervisor_dashboard.dart';
import '../../widgets/non_dashboard_screen.dart';

class SupervisorTaskApprovalScreen extends StatefulWidget {
  final String supervisorName;
  const SupervisorTaskApprovalScreen({super.key, required this.supervisorName});

  @override
  State<SupervisorTaskApprovalScreen> createState() => _SupervisorTaskApprovalScreenState();
}

class _SupervisorTaskApprovalScreenState extends State<SupervisorTaskApprovalScreen> {
  late Box<TaskModel> taskBox;

  @override
  void initState() {
    super.initState();
    taskBox = Hive.box<TaskModel>('tasks');
    taskBox.watch().listen((_) => setState(() {}));
  }

  List<TaskModel> get _pendingApprovals {
    return taskBox.values
        .where((t) =>
            t.supervisor == widget.supervisorName && t.status == 'waiting_approval')
        .toList();
  }

  void _approve(TaskModel task) {
    task.status = 'approved';
    task.remark = '';
    task.save();
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Task approved')));
  }

  void _rejectWithRemark(TaskModel task) {
    final TextEditingController remarkController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Reject Task',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 12),
            TextField(
              controller: remarkController,
              maxLines: 4,
              decoration: const InputDecoration(
                  labelText: 'Reason for rejection', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel')),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      final remark = remarkController.text.trim();
                      if (remark.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Please provide a reason')));
                        return;
                      }
                      task.status = 'rejected';
                      task.remark = remark;
                      task.save();
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Task rejected')));
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                    child: const Text('Reject'),
                  ),
                )
              ],
            )
          ],
        ),
      ),
    );
  }

  String _formatDeadline(DateTime? dt) {
    if (dt == null) return '';
    return DateFormat('yyyy-MM-dd HH:mm').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final approvals = _pendingApprovals;

    return NonDashboardScreen(
      title: 'Approval Queue',
      dashboardScreen: const SupervisorDashboard(supervisorName: ''),
      body: approvals.isEmpty
          ? const Center(child: Text('No tasks waiting for approval'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: approvals.length,
              itemBuilder: (context, index) {
                final t = approvals[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    title: Text(t.title,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Assigned to: ${t.assignedTo}'),
                        if (t.deadline != null)
                          Text('Deadline: ${_formatDeadline(t.deadline)}'),
                      ],
                    ),
                    isThreeLine: true,
                    trailing: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ElevatedButton(
                          onPressed: () => _approve(t),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                          child: const Text('Approve'),
                        ),
                        const SizedBox(height: 6),
                        ElevatedButton(
                          onPressed: () => _rejectWithRemark(t),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                          child: const Text('Reject'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
