import 'package:flutter/material.dart';

class TaskListSection extends StatelessWidget {
  final Map<String, List<String>> staffTasks;
  final Function(String, int) onRemoveTask;

  const TaskListSection({
    super.key,
    required this.staffTasks,
    required this.onRemoveTask,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: staffTasks.entries.map((entry) {
        final staff = entry.key;
        final tasks = entry.value;

        return Card(
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 8),
          child: ExpansionTile(
            title: Text(
              staff,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            children: tasks.isEmpty
                ? [
                    const ListTile(
                      title: Text("No tasks assigned yet."),
                    ),
                  ]
                : tasks.asMap().entries.map((taskEntry) {
                    final index = taskEntry.key;
                    final task = taskEntry.value;

                    return ListTile(
                      title: Text(task),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () => onRemoveTask(staff, index),
                      ),
                    );
                  }).toList(),
          ),
        );
      }).toList(),
    );
  }
}
