import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import '../../models/task_model.dart';

class AssignTaskScreen extends StatefulWidget {
  final String supervisorName;
  const AssignTaskScreen({super.key, required this.supervisorName});

  @override
  State<AssignTaskScreen> createState() => _AssignTaskScreenState();
}

class _AssignTaskScreenState extends State<AssignTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _deadlineController = TextEditingController();
  DateTime? _deadline;
  String? _assignedTo;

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
  }

  void _loadStaff() {
    final allStaff = userBox.values
        .where((u) => u is Map && (u['role']?.toString().toLowerCase() == 'staff'))
        .map((u) => u['name']?.toString() ?? 'Unnamed')
        .toList();

    setState(() {
      staffList = allStaff;
      if (_assignedTo == null && staffList.isNotEmpty) _assignedTo = staffList.first;
    });
  }

  Future<void> _pickDeadline() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _deadline ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_deadline ?? DateTime.now()),
    );
    if (time == null) return;

    setState(() {
      _deadline = DateTime(date.year, date.month, date.day, time.hour, time.minute);
      _deadlineController.text = DateFormat('yyyy-MM-dd HH:mm').format(_deadline!);
    });
  }

  void _saveTask() {
    if (!_formKey.currentState!.validate()) return;

    final task = TaskModel(
      title: _title.text.trim(),
      description: _description.text.trim(),
      assignedTo: _assignedTo ?? '',
      supervisor: widget.supervisorName,
      deadline: _deadline,
      status: 'pending',
      remark: '',
    );

    taskBox.add(task);

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Task created')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Assign Task'), backgroundColor: Colors.pinkAccent),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (v) => v == null || v.isEmpty ? 'Enter title' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _description,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 3,
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _assignedTo,
                items: staffList.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) => setState(() => _assignedTo = v),
                decoration: const InputDecoration(labelText: 'Assign to'),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _deadlineController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Deadline (optional)',
                  hintText: 'Select date & time',
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                onTap: _pickDeadline,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _saveTask,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.pinkAccent),
                child: const Text('Create Task'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
