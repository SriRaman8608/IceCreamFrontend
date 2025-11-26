import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../app_styles.dart';
import 'inventory_product_list.dart';
import 'inventory_stock_list.dart';
import 'add_stock_popup.dart';
import 'add_product_popup.dart';

import '../../../../models/product_model.dart'; // Make sure your ProductModel is imported
import '../widgets/product_tile.dart';
import '../widgets/product_card.dart';
import '../widgets/stock_card.dart';

class InventoryScreen extends StatefulWidget {
  final String adminName;
  const InventoryScreen({super.key, required this.adminName});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Box<ProductModel> productBox;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // Access the already opened box
    productBox = Hive.box<ProductModel>('products');
  }

  // -----------------------------
  // ADD PRODUCT POPUP
  // -----------------------------
  Future<void> _openAddProduct() async {
    await showDialog(
      context: context,
      builder: (_) => const AddProductPopup(),
    );
    setState(() {}); // Refresh after adding
  }

  // -----------------------------
  // ADD STOCK by selecting product
  // -----------------------------
  Future<void> _openAddStockBySelect() async {
    if (productBox.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add a product first')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Select product to add stock'),
        content: SizedBox(
          width: 400,
          height: 400,
          child: ListView.builder(
            itemCount: productBox.length,
            itemBuilder: (context, i) {
              final p = productBox.getAt(i);
              return ListTile(
                title: Text(p!.name),
                subtitle: Text('Stock: ${p.stock}'),
                onTap: () {
                  Navigator.pop(context);
                  showDialog(
                    context: context,
                    builder: (_) => AddStockPopup(product: p),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  // -----------------------------
  // UI
  // -----------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory'),
        backgroundColor: AppColors.primary,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Products'),
            Tab(text: 'Stock'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          InventoryProductList(adminName: widget.adminName),
          const InventoryStockList(),
        ],
      ),
      floatingActionButton: ValueListenableBuilder(
        valueListenable: productBox.listenable(),
        builder: (context, Box<ProductModel> box, _) {
          final index = _tabController.index;

          if (index == 0) {
            return FloatingActionButton(
              onPressed: _openAddProduct,
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.add),
              tooltip: 'Add Product',
            );
          } else {
            return FloatingActionButton(
              onPressed: _openAddStockBySelect,
              backgroundColor: AppColors.success,
              child: const Icon(Icons.add),
              tooltip: 'Add Stock',
            );
          }
        },
      ),
    );
  }
}
