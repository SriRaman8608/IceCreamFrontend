import 'package:flutter/material.dart';
import '../../../../models/product_model.dart';
import '../services/product_service.dart';
import './add_stock_popup.dart';

class ProductDetailsScreen extends StatefulWidget {
  final ProductModel product;
  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.product.name)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Price: \$${widget.product.price}', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            Text('Stock: ${widget.product.stock}', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                await showDialog(
                  context: context,
                  builder: (_) => AddStockPopup(product: widget.product),
                );
                setState(() {}); // Refresh stock count
              },
              child: const Text('Add Stock'),
            ),
          ],
        ),
      ),
    );
  }
}
