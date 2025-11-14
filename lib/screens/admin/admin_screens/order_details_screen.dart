import 'package:flutter/material.dart';
import '../../../models/order_model.dart';

class OrderDetailsScreen extends StatelessWidget {
  final OrderModel order;

  const OrderDetailsScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Order Details"),
        backgroundColor: Colors.pinkAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _infoRow("Customer Name:", order.customerName),
            const SizedBox(height: 8),
            _infoRow("Contact:", order.contact),
            const SizedBox(height: 16),
            const Text("Items:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.separated(
                itemCount: order.items.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (context, index) {
                  final item = order.items[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(item.name),
                    subtitle: Text("₹${item.price.toStringAsFixed(2)} x ${item.quantity}"),
                    trailing: Text("₹${(item.price * item.quantity).toStringAsFixed(2)}"),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            _infoRow("Total Amount:", "₹${_calculateTotal(order.items).toStringAsFixed(2)}"),
            const SizedBox(height: 8),
            _infoRow("Status:", order.status),
            const SizedBox(height: 8),
            _infoRow("Created At:", _formatDate(order.createdAt)),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      children: [
        Expanded(flex: 3, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold))),
        Expanded(flex: 5, child: Text(value)),
      ],
    );
  }

  double _calculateTotal(List<OrderItem> items) {
    return items.fold(0, (sum, item) => sum + (item.price * item.quantity));
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}';
  }
}
