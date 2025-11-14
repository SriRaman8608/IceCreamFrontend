import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../models/order_model.dart';
import '../../../models/bulk_order_model.dart';
import 'bulk_order_details_screen.dart';
import 'order_details_screen.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Box<OrderModel> ordersBox;
  late Box<BulkOrderModel> bulkOrdersBox;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // ✅ Use Hive.box directly; do NOT openBox again
    ordersBox = Hive.box<OrderModel>('orders');
    bulkOrdersBox = Hive.box<BulkOrderModel>('bulk_orders');

    // Listen for changes and update UI
    ordersBox.listenable().addListener(() => setState(() {}));
    bulkOrdersBox.listenable().addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}';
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
    return Chip(
      label: Text(status),
      backgroundColor: bg.withOpacity(0.15),
      labelStyle: TextStyle(color: bg),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Orders"),
        backgroundColor: Colors.pinkAccent,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "Small Orders"),
            Tab(text: "Bulk Orders"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // ---------------- Small Orders Tab ----------------
          ValueListenableBuilder(
            valueListenable: ordersBox.listenable(),
            builder: (context, Box<OrderModel> box, _) {
              final orders = box.values.toList().reversed.toList();
              if (orders.isEmpty) return const Center(child: Text("No small orders yet."));
              return ListView.separated(
                itemCount: orders.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final order = orders[index];
                  return ListTile(
                    title: Text(order.customerName),
                    subtitle: Text('${_formatDate(order.createdAt)} · ${order.items.length} items'),
                    trailing: _statusChip(order.status),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => OrderDetailsScreen(order: order)),
                      );
                    },
                  );
                },
              );
            },
          ),

          // ---------------- Bulk Orders Tab ----------------
          ValueListenableBuilder(
            valueListenable: bulkOrdersBox.listenable(),
            builder: (context, Box<BulkOrderModel> box, _) {
              final orders = box.values.toList().reversed.toList();
              if (orders.isEmpty) return const Center(child: Text("No bulk orders yet."));
              return ListView.separated(
                itemCount: orders.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final order = orders[index];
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
        ],
      ),
    );
  }
}
