import 'package:flutter/material.dart';

class CustomerNotifyScreen extends StatelessWidget {
  const CustomerNotifyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifications = [
      "Your order has been shipped!",
      "Special offer: Buy 1 Get 1 Free!",
      "New flavor added: Mango Magic 🍋"
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifications"),
        backgroundColor: Colors.pinkAccent,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          return Card(
            color: Colors.pinkAccent.shade100,
            child: ListTile(
              leading: const Icon(Icons.notifications, color: Colors.pinkAccent),
              title: Text(notifications[index]),
            ),
          );
        },
      ),
    );
  }
}
