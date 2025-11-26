import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../models/product_model.dart';
import '../app_styles.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onEdit;
  final VoidCallback onAddStock;
  final VoidCallback onViewStockHistory;

  const ProductCard({
    super.key,
    required this.product,
    required this.onEdit,
    required this.onAddStock,
    required this.onViewStockHistory,
  });

  @override
  Widget build(BuildContext context) {
    final isLow = product.stock <= product.lowStockThreshold;
    return Card(
      color: AppColors.card,
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: product.imageUrl != null && product.imageUrl!.isNotEmpty
            ? ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.file(File(product.imageUrl!), width: 64, height: 64, fit: BoxFit.cover))
            : const Icon(Icons.icecream, size: 48, color: AppColors.primary),
        title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('${product.category} • ₹${product.price.toStringAsFixed(2)}', style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 6),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isLow ? AppColors.danger.withOpacity(0.12) : AppColors.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('Stock: ${product.stock}', style: const TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ],
        ),
        trailing: Wrap(
          spacing: 6,
          children: [
            IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: onEdit),
            IconButton(icon: const Icon(Icons.add, color: Colors.green), onPressed: onAddStock),
            IconButton(icon: const Icon(Icons.history, color: Colors.grey), onPressed: onViewStockHistory),
          ],
        ),
      ),
    );
  }
}
