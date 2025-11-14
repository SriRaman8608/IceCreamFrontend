import 'package:flutter/material.dart';

class ReportsScreen extends StatelessWidget {
  final String supervisorName;
  const ReportsScreen({super.key, required this.supervisorName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Reports"),
        backgroundColor: Colors.pinkAccent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: Text(
          "Supervisor reports for $supervisorName",
          style: const TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
