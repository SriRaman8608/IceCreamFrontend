import 'dart:io';
import 'package:flutter/material.dart';

class EmployeeDetailsPopup extends StatelessWidget {
  final Map<String, dynamic> user;
  final double pendingAmount;

  const EmployeeDetailsPopup({
    super.key,
    required this.user,
    required this.pendingAmount,
  });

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
    final statusText = pendingAmount > 0 ? "Salary Pending" : "Salary Credited";
    final statusColor = pendingAmount > 0 ? Colors.red : Colors.green;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundImage: (user['photoPath'] != null && user['photoPath'] != '')
                ? FileImage(File(user['photoPath']))
                : null,
            child: (user['photoPath'] == null || user['photoPath'] == '')
                ? const Icon(Icons.person)
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              user['name'] ?? 'Unnamed',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Row(
            children: [
              const Text("Role: "),
              Expanded(child: Text(user['role'] ?? '-')),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Text("Monthly Salary: "),
              Expanded(child: Text("₹${(user['salary'] ?? 0).toStringAsFixed(2)}")),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Text("Joining: "),
              Expanded(child: Text(_formatDate(user['joiningDate']))),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(statusText, style: TextStyle(fontWeight: FontWeight.bold, color: statusColor)),
              Text("Pending: ₹${pendingAmount.toStringAsFixed(2)}",
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Close")),
      ],
    );
  }
}
