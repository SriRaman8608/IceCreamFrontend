import 'package:flutter/material.dart';
import '../../../../models/product_model.dart';
import '../../../../models/stock_history_model.dart';
import 'package:hive_flutter/hive_flutter.dart';

class StockHistoryScreen extends StatelessWidget {
  final ProductModel product;
  const StockHistoryScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final Box<StockHistoryModel> hb = Hive.box<StockHistoryModel>('stock_history');
    final entries = hb.values.where((h) => h.productId == product.id).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return Scaffold(
      appBar: AppBar(title: Text('${product.name} - History')),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: entries.length,
        itemBuilder: (context, i) {
          final e = entries[i];
          return ListTile(
            leading: Icon(e.change > 0 ? Icons.add : Icons.remove, color: e.change > 0 ? Colors.green : Colors.red),
            title: Text('${e.change > 0 ? '+' : ''}${e.change}'),
            subtitle: Text(e.note),
            trailing: Text('${e.timestamp.day}/${e.timestamp.month}/${e.timestamp.year} ${e.timestamp.hour.toString().padLeft(2,'0')}:${e.timestamp.minute.toString().padLeft(2,'0')}'),
          );
        },
      ),
    );
  }
}
