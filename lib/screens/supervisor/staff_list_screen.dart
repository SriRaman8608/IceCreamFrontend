import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../../models/task_model.dart';
import '../../widgets/app_drawer.dart';

class StaffListScreen extends StatefulWidget {
  final String supervisorName;
  const StaffListScreen({super.key, required this.supervisorName});

  @override
  State<StaffListScreen> createState() => _StaffListScreenState();
}

class _StaffListScreenState extends State<StaffListScreen> {
  late Box userBox;
  late Box<TaskModel> taskBox;
  List<String> staffList = [];

  @override
  void initState() {
    super.initState();
    userBox = Hive.box('users');
    taskBox = Hive.box<TaskModel>('tasks');
    _loadStaff();
    userBox.watch().listen((_) => _loadStaff());
    taskBox.watch().listen((_) => setState(() {}));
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

  int _countPendingFor(String staff) {
    return taskBox.values.where((t) => t.assignedTo == staff && t.supervisor == widget.supervisorName && t.status != 'approved').length;
  }

  int _countApprovedFor(String staff) {
    return taskBox.values.where((t) => t.assignedTo == staff && t.supervisor == widget.supervisorName && t.status == 'approved').length;
  }

  @override
  Widget build(BuildContext context) {
    if (staffList.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Staff List'), backgroundColor: Colors.pinkAccent),
        body: const Center(child: Text('No staff found')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Staff List'), backgroundColor: Colors.pinkAccent),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: staffList.length,
        itemBuilder: (context, index) {
          final staff = staffList[index];
          final pending = _countPendingFor(staff);
          final approved = _countApprovedFor(staff);

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: ListTile(
              title: Text(staff),
              subtitle: Text('Pending: $pending • Approved: $approved'),
              onTap: () {
                // open staff task view (optional)
                Navigator.push(context, MaterialPageRoute(builder: (_) => Scaffold(
                  appBar: AppBar(title: Text('$staff - Tasks'), backgroundColor: Colors.pinkAccent),
                  drawer: AppDrawer(role: 'supervisor'),
                  body: ListView(
                    children: taskBox.values.where((t) => t.assignedTo == staff && t.supervisor == widget.supervisorName)
                      .map((t) => ListTile(
                        title: Text(t.title),
                        subtitle: Text('Status: ${t.status}${t.remark.isNotEmpty ? '\nRemark: ${t.remark}' : ''}'),
                      )).toList(),
                  ),
                )));
              },
            ),
          );
        },
      ),
    );
  }
}
