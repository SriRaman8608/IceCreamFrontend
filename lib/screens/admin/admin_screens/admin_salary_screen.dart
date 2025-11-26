import 'dart:io';
import 'package:flutter/material.dart';
import '../../admin/admin_screens/user_service.dart';
import '../widgets/payment_screen.dart';
import '../widgets/employee_details_popup.dart';
import '../widgets/salary_month_selector_popup.dart';

class AdminSalaryScreen extends StatefulWidget {
  const AdminSalaryScreen({super.key});

  @override
  State<AdminSalaryScreen> createState() => _AdminSalaryScreenState();
}

class _AdminSalaryScreenState extends State<AdminSalaryScreen> {
  List<Map<String, dynamic>> employees = [];
  bool loading = true;
  int unpaidCount = 0;

  @override
  void initState() {
    super.initState();
    _loadEmployees();
  }

  Future<void> _loadEmployees() async {
    setState(() => loading = true);
    employees = await UserService.getUsers();
    unpaidCount = await UserService.getUnpaidEmployeesCount();
    setState(() => loading = false);
  }

  // When tapping the tile show details popup (rule 4)
  void _showDetails(Map<String, dynamic> emp) {
    final pending = UserService.pendingForUserMap(emp);
    showDialog(
      context: context,
      builder: (_) => EmployeeDetailsPopup(user: emp, pendingAmount: pending),
    );
  }

  // When tapping Pay Now -> open month selector, then PaymentScreen, await result
  Future<void> _payNow(Map<String, dynamic> emp, int index) async {
    final int? months = await showDialog<int>(
      context: context,
      builder: (_) => const SalaryMonthSelector(),
    );

    if (months == null) return; // cancelled

    // Navigate to existing PaymentScreen and await result (expect true on success)
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentScreen(
          employee: emp,
          index: index,
          monthsToPay: months,
        ),
      ),
    );

    if (result == true) {
      // mark as paid for 'months' months
      await UserService.markSalaryPaid(index, months);
      await _loadEmployees();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Salary credited successfully")));
    }
  }

  String _formatDate(dynamic date) {
    if (date == null) return "-";
    try {
      DateTime dt = date is DateTime ? date : DateTime.parse(date);
      return "${dt.day}/${dt.month}/${dt.year}";
    } catch (_) {
      return "-";
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Scaffold(
        appBar: AppBar(title: const Text("Credit Employee Salary"), backgroundColor: Colors.pinkAccent),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Credit Employee Salary"), backgroundColor: Colors.pinkAccent),
      body: employees.isEmpty
          ? const Center(child: Text("No employees available"))
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Text("Unpaid Employees: $unpaidCount", style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.refresh),
                        onPressed: _loadEmployees,
                        tooltip: "Reload",
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: employees.length,
                    itemBuilder: (context, index) {
                      final emp = employees[index];
                      final pending = UserService.pendingForUserMap(emp);
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 3,
                        child: ListTile(
                          onTap: () => _showDetails(emp),
                          leading: CircleAvatar(
                            radius: 28,
                            backgroundImage: (emp['photoPath'] != null && emp['photoPath'] != '') ? FileImage(File(emp['photoPath'])) : null,
                            child: (emp['photoPath'] == null || emp['photoPath'] == '') ? const Icon(Icons.person) : null,
                          ),
                          title: Text(emp['name'] ?? 'Unnamed'),
                          subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text("Role: ${emp['role'] ?? '-'}"),
                            Text("Salary: ₹${(emp['salary'] ?? 0).toStringAsFixed(2)}"),
                            Text("Joining: ${_formatDate(emp['joiningDate'])}"),
                            if (pending > 0) Text("Pending: ₹${pending.toStringAsFixed(2)}", style: const TextStyle(color: Colors.red)),
                          ]),
                          trailing: ElevatedButton(
                            onPressed: pending > 0 ? () => _payNow(emp, index) : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: pending > 0 ? Colors.orangeAccent : Colors.green,
                            ),
                            child: pending > 0 ? const Text("Pay Now") : const Text("Credited"),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
