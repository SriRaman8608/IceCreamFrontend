import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import '../../models/task_model.dart';
import '../../widgets/app_drawer.dart';

class StaffTaskScreen extends StatefulWidget {
  final String staffName;
  const StaffTaskScreen({super.key, required this.staffName});

  @override
  State<StaffTaskScreen> createState() => _StaffTaskScreenState();
}

class _StaffTaskScreenState extends State<StaffTaskScreen> {
  late Box<TaskModel> taskBox;

  @override
  void initState() {
    super.initState();
    taskBox = Hive.box<TaskModel>('tasks');
    taskBox.watch().listen((_) => setState(() {}));
  }

  void _markCompleted(TaskModel task) {
    if (task.status == 'pending' || task.status == 'rejected') {
      task.status = 'waiting_approval';
      task.remark = '';
      task.save();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Marked completed (Waiting for Approval)')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tasks = taskBox.values.where((t) => t.assignedTo == widget.staffName).toList();

    return Scaffold(
      appBar: AppBar(title: const Text("My Tasks"), backgroundColor: Colors.pinkAccent),
      drawer: AppDrawer(role: 'staff', userName: widget.staffName),
      body: tasks.isEmpty
          ? const Center(child: Text("No tasks assigned yet.", style: TextStyle(fontSize: 18)))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                final isWaiting = task.status == 'waiting_approval';
                final isApproved = task.status == 'approved';
                final isRejected = task.status == 'rejected';

                return Card(
                  color: isApproved
                      ? Colors.greenAccent.shade100
                      : (isWaiting ? Colors.amber.shade100 : Colors.pinkAccent.shade100),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 4,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    title: Text(task.title,
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isApproved ? Colors.black : Colors.white)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Supervisor: ${task.supervisor}'),
                        if (task.deadline != null)
                          Text('Deadline: ${DateFormat('yyyy-MM-dd HH:mm').format(task.deadline!)}'),
                        if (isRejected && task.remark.isNotEmpty)
                          Text('Rejected: ${task.remark}'),
                      ],
                    ),
                    trailing: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          task.status == 'pending'
                              ? 'Pending'
                              : (task.status == 'waiting_approval'
                                  ? 'Completed (Waiting for Approval)'
                                  : (task.status == 'approved' ? 'Approved' : 'Rejected')),
                          style: TextStyle(color: isApproved ? Colors.green : Colors.black87),
                        ),
                        const SizedBox(height: 8),
                        if (!isWaiting && !isApproved)
                          ElevatedButton(
                            onPressed: () => _markCompleted(task),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
                            child: const Text('Mark Completed', style: TextStyle(color: Colors.pinkAccent)),
                          )
                        else
                          const SizedBox.shrink(),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
