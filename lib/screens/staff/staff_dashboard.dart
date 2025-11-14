import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import '../../models/task_model.dart';
import '../../widgets/app_drawer.dart';

class StaffDashboard extends StatefulWidget {
  const StaffDashboard({super.key});

  @override
  State<StaffDashboard> createState() => _StaffDashboardState();
}

class _StaffDashboardState extends State<StaffDashboard> {
  late Box<TaskModel> taskBox;
  late Box userBox;

  List<TaskModel> allTasks = [];
  List<String> staffList = [];
  String? loggedInStaff;

  @override
  void initState() {
    super.initState();
    taskBox = Hive.box<TaskModel>('tasks');
    userBox = Hive.box('users');

    _loadTasksAndStaff();

    taskBox.watch().listen((_) => _loadTasksAndStaff());
    userBox.watch().listen((_) => _loadTasksAndStaff());

    // Ask for staff selection immediately after login
    WidgetsBinding.instance.addPostFrameCallback((_) => _askStaffSelection());
  }

  void _loadTasksAndStaff() {
    final tasks = taskBox.values.toList();
    final allStaff = userBox.values
        .where((u) => u is Map && (u['role']?.toString().toLowerCase() == 'staff'))
        .map((u) => u['name']?.toString() ?? 'Unnamed')
        .toList();

    setState(() {
      allTasks = tasks;
      staffList = allStaff;
    });
  }

  Future<void> _askStaffSelection() async {
    final selected = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        String? tempSelected;
        return AlertDialog(
          title: const Text('Select Staff'),
          content: DropdownButtonFormField<String>(
            decoration: const InputDecoration(
              labelText: 'Staff Name',
              border: OutlineInputBorder(),
            ),
            items: staffList.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: (v) => tempSelected = v,
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(context, tempSelected),
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );

    if (selected != null) {
      setState(() => loggedInStaff = selected);
    }
  }

  void _takeOverTask(TaskModel task) async {
    if (task.assignedTo == loggedInStaff) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirm Take Over'),
        content: Text('Do you want to take over "${task.title}" from ${task.assignedTo}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Take Over')),
        ],
      ),
    );

    if (confirm != true) return;

    task.assignedTo = loggedInStaff!;
    task.save();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Task taken over successfully.')),
    );

    _loadTasksAndStaff();
  }

  void _markTaskCompleted(TaskModel task) {
    if (task.assignedTo != loggedInStaff) return; // Cannot complete someone else's task

    if (task.status == 'pending' || task.status == 'rejected') {
      task.status = 'waiting_approval';
      task.remark = '';
      task.save();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Marked completed (Waiting for Approval)')),
      );
    }

    _loadTasksAndStaff();
  }

  String _displayStatus(TaskModel t) {
    switch (t.status) {
      case 'pending':
        return 'Pending';
      case 'waiting_approval':
        return 'Completed (Waiting Approval)';
      case 'approved':
        return 'Approved ✅';
      case 'rejected':
        return 'Rejected ❌';
      default:
        return t.status;
    }
  }

  Color _statusColor(TaskModel t) {
    switch (t.status) {
      case 'pending':
        return Colors.orange;
      case 'waiting_approval':
        return Colors.amber;
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatDeadline(DateTime? dt) {
    if (dt == null) return '';
    return DateFormat('yyyy-MM-dd HH:mm').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    if (loggedInStaff == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final myTasks = allTasks.where((t) => t.assignedTo == loggedInStaff).toList();
    final otherTasks = allTasks.where((t) => t.assignedTo != loggedInStaff).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Staff Dashboard'), backgroundColor: Colors.pinkAccent),
      drawer: AppDrawer(role: 'staff', userName: loggedInStaff!),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Logged in as: $loggedInStaff', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),

              // My Tasks Section
              const Text("My Tasks (Pending / Waiting Approval)", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              if (myTasks.isEmpty)
                const Text("No pending tasks.")
              else
                ...myTasks.map((t) => _taskCard(t, canComplete: true)),

              const SizedBox(height: 20),
              // Other Staff Tasks
              const Text("Other Staff Tasks (Can Take Over)", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              if (otherTasks.isEmpty)
                const Text("No tasks from other staff.")
              else
                ...otherTasks.map((t) => _taskCard(t, canComplete: false)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _taskCard(TaskModel t, {required bool canComplete}) {
    return Card(
      color: t.status == 'waiting_approval'
          ? Colors.amber.shade100
          : t.status == 'approved'
              ? Colors.green.shade100
              : Colors.pinkAccent.shade100,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Assigned to: ${t.assignedTo}", style: const TextStyle(color: Colors.black87)),
            Text("Supervisor: ${t.supervisor}", style: const TextStyle(color: Colors.black87)),
            if (t.deadline != null) Text("Deadline: ${_formatDeadline(t.deadline)}", style: const TextStyle(color: Colors.black87)),
            if (t.status == 'rejected' && t.remark.isNotEmpty)
              Text("Rejected: ${t.remark}", style: const TextStyle(color: Colors.black87)),
            const SizedBox(height: 8),
            Chip(
              label: Text(_displayStatus(t)),
              backgroundColor: _statusColor(t).withOpacity(0.15),
              labelStyle: TextStyle(color: _statusColor(t)),
            ),
          ],
        ),
        trailing: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (canComplete && (t.status == 'pending' || t.status == 'rejected'))
              ElevatedButton(
                onPressed: () => _markTaskCompleted(t),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
                child: const Text("Mark Completed", style: TextStyle(color: Colors.pinkAccent)),
              ),
            if (!canComplete)
              ElevatedButton(
                onPressed: () => _takeOverTask(t),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
                child: const Text("Take Over", style: TextStyle(color: Colors.pinkAccent)),
              ),
          ],
        ),
      ),
    );
  }
}
