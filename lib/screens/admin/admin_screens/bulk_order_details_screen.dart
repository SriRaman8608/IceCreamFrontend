import 'package:flutter/material.dart';
import '../../../models/bulk_order_model.dart';

class BulkOrderDetailsScreen extends StatefulWidget {
  final BulkOrderModel order;

  const BulkOrderDetailsScreen({super.key, required this.order});

  @override
  State<BulkOrderDetailsScreen> createState() => _BulkOrderDetailsScreenState();
}

class _BulkOrderDetailsScreenState extends State<BulkOrderDetailsScreen> {
  late String _status;

  @override
  void initState() {
    super.initState();
    _status = widget.order.status;
  }

  void _updateStatus(String newStatus) {
    setState(() => _status = newStatus);

    // Update Hive safely
    widget.order.status = newStatus;
    widget.order.save();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Status updated to $newStatus')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;

    return Scaffold(
      appBar: AppBar(title: const Text("Bulk Order Details"), backgroundColor: Colors.pinkAccent),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Customer: ${order.customerName}", style: const TextStyle(fontWeight: FontWeight.bold)),
            Text("Contact: ${order.contact}"),
            const SizedBox(height: 12),
            Text("Quantity: ${order.quantity}"),
            const SizedBox(height: 12),
            Text("Notes: ${order.notes.isEmpty ? '—' : order.notes}"),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('Status:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                Chip(label: Text(_status)),
              ],
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              children: [
                ElevatedButton(
                  onPressed: () => _updateStatus('Approved'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  child: const Text('Approve'),
                ),
                ElevatedButton(
                  onPressed: () => _updateStatus('Completed'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                  child: const Text('Complete'),
                ),
                ElevatedButton(
                  onPressed: () => _updateStatus('Declined'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  child: const Text('Decline'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
