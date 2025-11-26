import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../models/product_model.dart';
import '../services/product_service.dart';
import '../services/stock_service.dart';
import '../widgets/product_card.dart';
import 'add_product_popup.dart';
import 'edit_product_popup.dart';
import 'add_stock_popup.dart';
import 'stock_history_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final Box<ProductModel> _box = Hive.box<ProductModel>('products');

  void _openAdd() async {
    await showDialog(context: context, builder: (_) => const AddProductPopup());
    setState(() {});
  }

  void _edit(ProductModel p) async {
    await showDialog(context: context, builder: (_) => EditProductPopup(product: p));
    setState(() {});
  }

  void _addStock(ProductModel p) async {
    await showDialog(context: context, builder: (_) => AddStockPopup(product: p));
    setState(() {});
  }

  void _viewHistory(ProductModel p) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => StockHistoryScreen(product: p)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(onPressed: _openAdd, icon: const Icon(Icons.add), label: const Text('Add Product'), backgroundColor: Colors.pinkAccent),
      body: ValueListenableBuilder(
        valueListenable: _box.listenable(),
        builder: (context, Box<ProductModel> box, _) {
          if (box.isEmpty) return const Center(child: Text('No products yet'));
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: box.length,
            itemBuilder: (context, index) {
              final product = box.getAt(index)!;
              return ProductCard(
                product: product,
                onEdit: () => _edit(product),
                onAddStock: () => _addStock(product),
                onViewStockHistory: () => _viewHistory(product),
              );
            },
          );
        },
      ),
    );
  }
}
