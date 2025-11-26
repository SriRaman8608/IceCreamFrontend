import 'dart:io';
import 'package:flutter/material.dart';
import '../admin/admin_screens/user_service.dart';

class SalaryScreen extends StatefulWidget {
  const SalaryScreen({super.key});

  @override
  State<SalaryScreen> createState() => _SalaryScreenState();
}

class _SalaryScreenState extends State<SalaryScreen> {
  List<Map<String, dynamic>> employees = [];

  @override
  void initState() {
    super.initState();
    _loadEmployees();
  }

  Future<void> _loadEmployees() async {
    employees = await UserService.getUsers();
    setState(() {});
  }

  DateTime? _parseDate(dynamic date) {
    if (date == null) return null;
    if (date is DateTime) return date;
    if (date is String) {
      try {
        return DateTime.parse(date);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  String _formatDate(dynamic date) {
    final dt = _parseDate(date);
    if (dt == null) return '-';
    return "${dt.day}/${dt.month}/${dt.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Salary Management"),
        backgroundColor: Colors.pinkAccent,
      ),
      body: employees.isEmpty
          ? const Center(child: Text("No employee salary data available."))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: employees.length,
              itemBuilder: (context, index) {
                final emp = employees[index];
                final bool salaryCredited = emp['salaryCredited'] ?? false;

                return Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 4,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      radius: 28,
                      backgroundImage: emp['photoPath'] != null &&
                              emp['photoPath'] != ''
                          ? FileImage(File(emp['photoPath']))
                          : null,
                      child: emp['photoPath'] == null || emp['photoPath'] == ''
                          ? const Icon(Icons.person)
                          : null,
                    ),
                    title: Text(emp['name'] ?? 'Unnamed'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Role: ${emp['role'] ?? '-'}"),
                        Text("Location: ${emp['location'] ?? '-'}"),
                        Text(
                            "Salary: ₹${emp['salary'] != null ? emp['salary'].toStringAsFixed(2) : '0.00'}"),
                        Text(
                            "Joining Date: ${_formatDate(emp['joiningDate'])}"),
                      ],
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: salaryCredited
                            ? Colors.green
                            : Colors.orangeAccent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        salaryCredited ? "Credited" : "Pending",
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
