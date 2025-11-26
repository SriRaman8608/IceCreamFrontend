import 'package:flutter/material.dart';

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key, required Map<String, dynamic> employee, required int index, required int monthsToPay});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Process Payment"),
        backgroundColor: Colors.pinkAccent,
      ),
      body: const Center(
        child: Text(
          "Payment Gateway Placeholder",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
