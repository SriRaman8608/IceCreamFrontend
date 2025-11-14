import 'package:flutter/material.dart';
import '../../models/bulk_order_model.dart';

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
    widget.order.status = newStatus;
    widget.order.save();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Status updated to $newStatus')));
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;

    return Scaffold(
      appBar: AppBar(title: const Text("Bulk Order Details"), backgroundColor: Colors.pinkAccent),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ListTile(
              title: Text(order.customerName, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(order.contact),
            ),
            const Divider(),
            Row(
              children: [
                const Text('Quantity:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                Text(order.quantity),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('Requested:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                Text('${order.createdAt.day}/${order.createdAt.month}/${order.createdAt.year} ${order.createdAt.hour.toString().padLeft(2, '0')}:${order.createdAt.minute.toString().padLeft(2, '0')}'),
              ],
            ),
            const SizedBox(height: 12),
            const Align(alignment: Alignment.centerLeft, child: Text('Notes:', style: TextStyle(fontWeight: FontWeight.bold))),
            const SizedBox(height: 6),
            Text(order.notes.isEmpty ? '—' : order.notes),
            const SizedBox(height: 20),
            Row(
              children: [
                const Text('Status:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                Chip(label: Text(_status)),
              ],
            ),
            const SizedBox(height: 24),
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
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                // optional: remove order
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Delete Order'),
                    content: const Text('Are you sure you want to delete this bulk order?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                      TextButton(
                        onPressed: () {
                          widget.order.delete();
                          Navigator.pop(context); // close dialog
                          Navigator.pop(context); // go back to list
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order deleted')));
                        },
                        child: const Text('Delete', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
              child: const Text('Delete Order'),
            ),
          ],
        ),
      ),
    );
  }
}
