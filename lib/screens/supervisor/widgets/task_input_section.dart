import 'package:flutter/material.dart';

class TaskInputSection extends StatelessWidget {
  final Map<String, List<String>> staffTasks;
  final String? selectedStaff;
  final Function(String?) onStaffChanged;
  final TextEditingController taskController;
  final VoidCallback onAddTask;

  const TaskInputSection({
    super.key,
    required this.staffTasks,
    required this.selectedStaff,
    required this.onStaffChanged,
    required this.taskController,
    required this.onAddTask,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: DropdownButton<String>(
            hint: const Text("Select Staff"),
            value: selectedStaff,
            isExpanded: true,
            items: staffTasks.keys.map((staff) {
              return DropdownMenuItem(
                value: staff,
                child: Text(staff),
              );
            }).toList(),
            onChanged: onStaffChanged,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 3,
          child: TextField(
            controller: taskController,
            decoration: const InputDecoration(
              labelText: "Enter Task",
              border: OutlineInputBorder(),
            ),
          ),
        ),
        const SizedBox(width: 10),
        ElevatedButton(
          onPressed: onAddTask,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.pinkAccent,
          ),
          child: const Text("Add"),
        ),
      ],
    );
  }
}
