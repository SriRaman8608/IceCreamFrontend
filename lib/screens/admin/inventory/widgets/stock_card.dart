import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../models/product_model.dart';

class StockCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onAddStock;
  final VoidCallback onViewHistory;

  const StockCard({
    super.key,
    required this.product,
    required this.onAddStock,
    required this.onViewHistory,
  });

  @override
  Widget build(BuildContext context) {
    final isLow = product.stock <= product.lowStockThreshold;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: product.imageUrl != null && product.imageUrl!.isNotEmpty
            ? ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.file(File(product.imageUrl!), width: 56, height: 56, fit: BoxFit.cover))
            : const Icon(Icons.inventory_2, size: 44, color: Colors.pinkAccent),
        title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('Stock: ${product.stock}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isLow) const Icon(Icons.warning_amber_rounded, color: Colors.redAccent),
            IconButton(icon: const Icon(Icons.add, color: Colors.green), onPressed: onAddStock),
            IconButton(icon: const Icon(Icons.history, color: Colors.blueGrey), onPressed: onViewHistory),
          ],
        ),
      ),
    );
  }
}
