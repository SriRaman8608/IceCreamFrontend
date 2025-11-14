import 'package:flutter/material.dart';

class NonDashboardScreen extends StatelessWidget {
  final String title;
  final Widget body;
  final Widget dashboardScreen; // Screen to go back to

  const NonDashboardScreen({
    super.key,
    required this.title,
    required this.body,
    required this.dashboardScreen,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.pinkAccent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => dashboardScreen),
            );
          },
        ),
      ),
      body: body,
    );
  }
}
