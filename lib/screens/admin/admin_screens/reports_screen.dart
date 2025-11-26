import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'admin_dashboard.dart';

class ReportsScreen extends StatefulWidget {
  final String adminName;
  const ReportsScreen({super.key, required this.adminName});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  late Box reportsBox;
  String filterRole = 'all'; // 'all', 'accountant', 'supervisor'

  @override
  void initState() {
    super.initState();
    reportsBox = Hive.box('reports');
  }

  List<Map> _getReports([String? roleFilter]) {
    final all = reportsBox.values.toList().cast<Map>();
    if (roleFilter == null || roleFilter == 'all') return all;
    return all.where((r) => r['role'] == roleFilter).toList();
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
              if (report == null)
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: "Source Role"),
                  value: "accountant",
                  items: const [
                    DropdownMenuItem(value: "accountant", child: Text("Accountant")),
                    DropdownMenuItem(value: "supervisor", child: Text("Supervisor")),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _tempRole = value!;
                    });
                  },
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
                // For existing: preserve old role/submittedBy if unchanged
                final newReport = {
                  'title': titleController.text.trim(),
                  'description': descController.text.trim(),
                  'updatedAt': DateTime.now().toIso8601String(),
                  'submittedBy': report?['submittedBy'] ?? 'Admin',
                  'role': report?['role'] ??
                      (_tempRole.isNotEmpty ? _tempRole : 'accountant'),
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

  String _tempRole = "accountant"; // For dropdown input in add report

  void _showReportDetail(Map report, int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(report['title']),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(report['description'] ?? '-'),
            const SizedBox(height: 10),
            Row(
              children: [
                Chip(
                  label: Text(
                    (report['role'] ?? '-').toString().toUpperCase(),
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  backgroundColor: (report['role'] == "accountant")
                      ? Colors.pinkAccent
                      : Colors.blueAccent,
                ),
                const SizedBox(width: 12),
                if (report['submittedBy'] != null)
                  Text(
                    "By: ${report['submittedBy']}",
                    style: const TextStyle(fontSize: 13, color: Colors.black87),
                  ),
              ],
            ),
            if (report['updatedAt'] != null)
              Text(
                "Updated: ${report['updatedAt'].toString().substring(0, 16).replaceFirst('T', ' ')}",
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Close")),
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

  Widget _dashboardCard(String label, int value, Color color) {
    return Card(
      color: color.withOpacity(0.08),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 6),
            Text(
              '$value',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 26,
                  color: color),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final all = _getReports('all');
    final byAccountant = _getReports('accountant');
    final bySupervisor = _getReports('supervisor');
    
    return Scaffold(
      appBar: AppBar(
        title: const Text("Reports"),
        backgroundColor: Colors.pinkAccent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => AdminDashboard(adminName: widget.adminName),
              ),
            );
          },
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 18.0, bottom: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _dashboardCard("Total Reports", all.length, Colors.deepPurple),
                _dashboardCard("Accountant", byAccountant.length, Colors.pinkAccent),
                _dashboardCard("Supervisor", bySupervisor.length, Colors.blueAccent),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text("All"),
                  selected: filterRole == 'all',
                  onSelected: (_) => setState(() => filterRole = 'all'),
                ),
                const SizedBox(width: 10),
                ChoiceChip(
                  label: const Text("Accountant"),
                  selected: filterRole == 'accountant',
                  onSelected: (_) => setState(() => filterRole = 'accountant'),
                ),
                const SizedBox(width: 10),
                ChoiceChip(
                  label: const Text("Supervisor"),
                  selected: filterRole == 'supervisor',
                  onSelected: (_) => setState(() => filterRole = 'supervisor'),
                ),
              ],
            ),
          ),
          const Divider(indent: 10, endIndent: 10),
          Expanded(
            child: Builder(
              builder: (context) {
                final filtered = _getReports(filterRole);
                if (filtered.isEmpty) {
                  return const Center(child: Text("No reports found."));
                }
                return ListView.builder(
                  itemCount: filtered.length,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  itemBuilder: (context, index) {
                    final report = filtered[index];
                    final listIndex = reportsBox.values.toList().indexOf(report);
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 7),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      child: ListTile(
                        title: Text(report['title'] ?? 'Untitled'),
                        subtitle: Text(
                          "${report['description']}".length > 50
                              ? "${report['description']}".substring(0, 50) + "..."
                              : "${report['description']}",
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _showReportDetail(report, listIndex),
                        leading: CircleAvatar(
                          backgroundColor: (report['role'] == "accountant")
                              ? Colors.pinkAccent
                              : Colors.blueAccent,
                          child: Text(
                            (report['role'] ?? "?").toString().substring(0, 1).toUpperCase(),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.pinkAccent,
        child: const Icon(Icons.add),
        onPressed: () => _showReportDialog(),
      ),
    );
  }
}
