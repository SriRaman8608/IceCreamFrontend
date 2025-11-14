import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../models/bulk_order_model.dart';
import '../orders/bulk_order_details_screen.dart';

class SupervisorBulkOrdersScreen extends StatelessWidget {
  const SupervisorBulkOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Box<BulkOrderModel> bulkBox = Hive.box<BulkOrderModel>('bulk_orders');

    return Scaffold(
      appBar: AppBar(title: const Text("Bulk Orders (Supervisor)"), backgroundColor: Colors.pinkAccent),
      body: ValueListenableBuilder(
        valueListenable: bulkBox.listenable(),
        builder: (context, Box<BulkOrderModel> box, _) {
          final orders = box.values.toList().reversed.toList();
          if (orders.isEmpty) {
            return const Center(child: Text("No bulk orders yet."));
          }
          return ListView.separated(
            itemCount: orders.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final order = orders[i];
              return ListTile(
                title: Text(order.customerName),
                subtitle: Text('${order.contact} · ${order.quantity}\n${_formatDate(order.createdAt)}'),
                isThreeLine: true,
                trailing: _statusChip(order.status),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => BulkOrderDetailsScreen(order: order)),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  Widget _statusChip(String status) {
    Color bg;
    switch (status.toLowerCase()) {
      case 'approved':
        bg = Colors.green;
        break;
      case 'completed':
        bg = Colors.blue;
        break;
      case 'declined':
        bg = Colors.red;
        break;
      default:
        bg = Colors.orange;
    }
    return Chip(label: Text(status), backgroundColor: bg.withOpacity(0.15), labelStyle: TextStyle(color: bg));
  }
}
