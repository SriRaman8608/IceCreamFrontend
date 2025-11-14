import 'package:flutter/material.dart';
import 'admin_dashboard.dart';

class ReviewsScreen extends StatelessWidget {
  final String adminName; // ✅ store admin name

  const ReviewsScreen({super.key, required this.adminName}); // ✅ fix constructor
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Read Reviews"),
      backgroundColor: Colors.pinkAccent,
      leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => AdminDashboard(adminName: adminName),
              ),
            );
          },
        ),
      ),
      body: const Center(child: Text("Reviews Screen")),
    );
  }
}