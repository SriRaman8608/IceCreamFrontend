import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class ReportsScreen extends StatefulWidget {
  final String userName; // The current accountant's name
  const ReportsScreen({super.key, required this.userName, required String supervisorName});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  late Box reportsBox;

  @override
  void initState() {
    super.initState();
    reportsBox = Hive.box('reports');
  }

  void _showReportDialog({Map? report, int? index}) {
    final titleController =
        TextEditingController(text: report != null ? report['title'] : '');
    final descController =
        TextEditingController(text: report != null ? report['description'] : '');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(report == null ? 'Add Report' : 'Edit Report'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descController,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.pinkAccent),
              onPressed: () {
                final newReport = {
                  'title': titleController.text.trim(),
                  'description': descController.text.trim(),
                  'updatedAt': DateTime.now().toIso8601String(),
                  'submittedBy': widget.userName,
                  'role': 'supervisor', // <<< FOR ACCOUNTANT
                };
                if (report == null) {
                  reportsBox.add(newReport);
                } else {
                  reportsBox.putAt(index!, newReport);
                }
                setState(() {});
                Navigator.pop(context);
              },
              child: Text(report == null ? "Add" : "Save"),
            ),
          ],
        );
      },
    );
  }

  void _showReportDetail(Map report, int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(report['title'] ?? 'Untitled'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(report['description'] ?? '-'),
            const SizedBox(height: 12),
            if (report['updatedAt'] != null)
              Text(
                "Updated: ${report['updatedAt'].toString().substring(0, 16).replaceFirst('T', ' ')}",
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: const Text("Close")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.pinkAccent),
            onPressed: () {
              Navigator.pop(context);
              _showReportDialog(report: report, index: index);
            },
            child: const Text("Edit"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reports = reportsBox.values
        .where((r) => r is Map && r['role'] == 'supervisor')
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Financial Reports"),
        backgroundColor: Colors.pinkAccent,
      ),
      body: reports.isEmpty
          ? const Center(child: Text("No reports found. Add a report!"))
          : ListView.builder(
              itemCount: reports.length,
              padding: const EdgeInsets.all(16),
              itemBuilder: (context, index) {
                final report = reports[index] as Map;
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  child: ListTile(
                    title: Text(report['title'] ?? 'Untitled'),
                    subtitle: Text(
                        (report['description'] ?? '').toString().substring(
                            0,
                            (report['description'] ?? '')
                                .length
                                .clamp(0, 50))),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showReportDetail(report, index),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.pinkAccent,
        child: const Icon(Icons.add),
        onPressed: () => _showReportDialog(),
      ),
    );
  }
}
