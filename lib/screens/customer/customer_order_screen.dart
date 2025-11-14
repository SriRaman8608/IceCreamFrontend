import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../models/order_model.dart';

class CustomerOrderScreen extends StatelessWidget {
  final String customerName;

  const CustomerOrderScreen({super.key, required this.customerName});

  @override
  Widget build(BuildContext context) {
    final ordersBox = Hive.box<OrderModel>('orders');

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Orders"),
        backgroundColor: Colors.pinkAccent,
      ),
      body: ValueListenableBuilder(
        valueListenable: ordersBox.listenable(),
        builder: (context, Box<OrderModel> box, _) {
          final orders = box.values
              .where((order) => order.customerName == customerName)
              .toList();

          if (orders.isEmpty) {
            return const Center(child: Text("No orders yet 🍧"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                color: Colors.pinkAccent.shade100,
                child: ExpansionTile(
                  title: Text(
                    "Order on ${order.createdAt.toLocal().toString().split(' ')[0]}",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text("Status: ${order.status}"),
                  children: [
                    ...order.items.map((item) => ListTile(
                          title: Text(item.name,
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(
                              "₹${item.price.toStringAsFixed(2)} x ${item.quantity}"),
                          trailing: Text(
                              "₹${(item.price * item.quantity).toStringAsFixed(2)}"),
                        )),
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Total",
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
                          Text(
                            "₹${order.totalAmount.toStringAsFixed(2)}",
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
