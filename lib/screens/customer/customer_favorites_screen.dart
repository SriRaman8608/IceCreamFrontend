import 'package:flutter/material.dart';

class CustomerFavoritesScreen extends StatelessWidget {
  const CustomerFavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> favoriteItems = [
      {'name': 'Chocolate Ice Cream', 'price': 120.0},
      {'name': 'Vanilla Cone', 'price': 80.0},
      {'name': 'Strawberry Sundae', 'price': 150.0},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Favorites / Wishlist"),
        backgroundColor: Colors.pinkAccent,
      ),
      body: favoriteItems.isEmpty
          ? const Center(
              child: Text(
                "Your favorite items will appear here ❤️",
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              itemCount: favoriteItems.length,
              itemBuilder: (context, index) {
                final item = favoriteItems[index];
                final String name = (item['name'] ?? 'Unknown') as String;
                final double price = (item['price'] ?? 0.0) as double;

                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    leading: const Icon(Icons.icecream, color: Colors.pinkAccent),
                    title: Text(name),
                    subtitle: Text("₹${price.toStringAsFixed(2)}"),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.redAccent),
                      onPressed: () {
                        // TODO: Remove from favorites
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}
