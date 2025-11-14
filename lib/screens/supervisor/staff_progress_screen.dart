import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import '../../models/task_model.dart';
import '../../widgets/app_drawer.dart';

class StaffProgressScreen extends StatefulWidget {
  final String supervisorName;
  const StaffProgressScreen({super.key, required this.supervisorName});

  @override
  State<StaffProgressScreen> createState() => _StaffProgressScreenState();
}

class _StaffProgressScreenState extends State<StaffProgressScreen> {
  late Box<TaskModel> taskBox;
  late Box userBox;
  List<String> staffList = [];

  @override
  void initState() {
    super.initState();
    taskBox = Hive.box<TaskModel>('tasks');
    userBox = Hive.box('users');

    _loadStaff();
    userBox.watch().listen((_) => _loadStaff());
    taskBox.watch().listen((event) => setState(() {}));
  }

  void _loadStaff() {
    final allStaff = userBox.values
        .where((u) => u is Map && (u['role']?.toString().toLowerCase() == 'staff'))
        .map((u) => u['name']?.toString() ?? 'Unnamed')
        .toList();

    setState(() {
      staffList = allStaff;
    });
  }

  double _getCompletion(String staffName) {
    final staffTasks = taskBox.values
        .where((t) =>
            t.assignedTo == staffName && t.supervisor == widget.supervisorName)
        .toList();
    if (staffTasks.isEmpty) return 0;

    final approvedTasks = staffTasks.where((t) => t.status == 'approved').length;
    return approvedTasks / staffTasks.length;
  }

  String _formatDeadline(DateTime? dt) {
    if (dt == null) return '';
    return DateFormat('yyyy-MM-dd HH:mm').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Staff Progress"),
        backgroundColor: Colors.pinkAccent,
      ),
      drawer: AppDrawer(role: 'supervisor'),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: staffList.isEmpty
            ? const Center(child: Text("No staff found."))
            : ListView.builder(
                itemCount: staffList.length,
                itemBuilder: (context, index) {
                  final staff = staffList[index];
                  final progress = _getCompletion(staff);

                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(staff,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: progress,
                            minHeight: 10,
                            backgroundColor: Colors.pinkAccent.shade100,
                            color: Colors.pinkAccent,
                          ),
                          const SizedBox(height: 4),
                          Text("${(progress * 100).toStringAsFixed(0)}% Completed"),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
