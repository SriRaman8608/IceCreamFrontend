import 'package:flutter/material.dart';

class SalaryScreen extends StatelessWidget {
  const SalaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Salary Management"),
        backgroundColor: Colors.pinkAccent,
      ),
      body: const Center(
        child: Text("Manage employee salary details here."),
      ),
    );
  }
}
