import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../models/product_model.dart';
import 'add_product_popup.dart';

class InventoryProductList extends StatefulWidget {
  final String adminName;
  const InventoryProductList({super.key, required this.adminName});

  @override
  State<InventoryProductList> createState() => _InventoryProductListState();
}

class _InventoryProductListState extends State<InventoryProductList> {
  final Box<ProductModel> productBox = Hive.box<ProductModel>('products');

  void _add() async {
    await showDialog(context: context, builder: (_) => const AddProductPopup());
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: productBox.listenable(),
      builder: (context, Box<ProductModel> box, _) {
        if (box.isEmpty) {
          return const Center(child: Text("No products yet"));
        }

        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _add,
            icon: const Icon(Icons.add),
            label: const Text("Add Product"),
            backgroundColor: Colors.pinkAccent,
          ),
          body: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: box.length,
            itemBuilder: (context, index) {
              final product = box.getAt(index)!;
              return ListTile(
                title: Text(product.name),
                subtitle: Text("Stock: ${product.stock}"),
              );
            },
          ),
        );
      },
    );
  }
}
