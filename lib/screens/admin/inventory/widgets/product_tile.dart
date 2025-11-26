import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../models/product_model.dart';

class ProductTile extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const ProductTile({super.key, required this.product, required this.onTap, this.onDelete});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: product.imageUrl != null && product.imageUrl!.isNotEmpty
          ? ClipRRect(borderRadius: BorderRadius.circular(6), child: Image.file(File(product.imageUrl!), width: 50, height: 50, fit: BoxFit.cover))
          : const Icon(Icons.icecream, color: Colors.pinkAccent),
      title: Text(product.name),
      subtitle: Text('Stock: ${product.stock} • ₹${product.price.toStringAsFixed(2)}'),
      onTap: onTap,
      trailing: onDelete != null ? IconButton(icon: const Icon(Icons.delete, color: Colors.redAccent), onPressed: onDelete) : null,
    );
  }
}
