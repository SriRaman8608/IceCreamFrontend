import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../models/product_model.dart';
import 'admin_dashboard.dart';

class InventoryScreen extends StatefulWidget {
  final String adminName;

  const InventoryScreen({super.key, required this.adminName});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final Box<ProductModel> productBox = Hive.box<ProductModel>('products');

  void _showAddProductDialog() {
    final nameController = TextEditingController();
    final flavorController = TextEditingController();
    final priceController = TextEditingController();
    final imageController = TextEditingController();
    final descController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Ice Cream Product 🍦'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Ice Cream Name'),
              ),
              TextField(
                controller: flavorController,
                decoration: const InputDecoration(labelText: 'Flavor (e.g., Vanilla, Chocolate)'),
              ),
              TextField(
                controller: priceController,
                decoration: const InputDecoration(labelText: 'Price'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: imageController,
                decoration: const InputDecoration(labelText: 'Image URL (optional)'),
              ),
              TextField(
                controller: descController,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.pinkAccent),
            onPressed: () {
              final name = nameController.text.trim();
              final flavor = flavorController.text.trim();
              final price = double.tryParse(priceController.text.trim()) ?? 0.0;
              final image = imageController.text.trim();
              final desc = descController.text.trim();

              if (name.isEmpty || flavor.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Name and flavor are required!")),
                );
                return;
              }

              final newProduct = ProductModel(
                name: name,
                category: flavor, // using flavor as category for simplicity
                price: price,
                imageUrl: image,
                description: desc,
              );

              productBox.add(newProduct);
              Navigator.pop(context);
              setState(() {});
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _deleteProduct(int index) {
    productBox.deleteAt(index);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Inventory Management"),
        backgroundColor: Colors.pinkAccent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => AdminDashboard(adminName: widget.adminName),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.pinkAccent,
        onPressed: _showAddProductDialog,
        child: const Icon(Icons.add),
      ),
      body: ValueListenableBuilder(
        valueListenable: productBox.listenable(),
        builder: (context, Box<ProductModel> box, _) {
          if (box.isEmpty) {
            return const Center(child: Text("No ice creams yet. Tap + to add 🍨"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: box.length,
            itemBuilder: (context, index) {
              final product = box.getAt(index)!;
              return Card(
                color: Colors.pink.shade50,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                elevation: 4,
                child: ListTile(
                  leading: product.imageUrl.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.network(
                            product.imageUrl,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.broken_image, color: Colors.pinkAccent),
                          ),
                        )
                      : const Icon(Icons.icecream, color: Colors.pinkAccent),
                  title: Text(
                    product.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${product.category} • ₹${product.price.toStringAsFixed(2)}\n${product.description}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.redAccent),
                    onPressed: () => _deleteProduct(index),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
