import 'package:flutter/material.dart';

class CustomerOffersScreen extends StatelessWidget {
  const CustomerOffersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Placeholder list of offers
    final offers = [
      {'title': 'Buy 1 Get 1 Free', 'description': 'On all ice cream cones'},
      {'title': '20% Off Sundaes', 'description': 'Valid this weekend only'},
      {'title': 'Combo Offer', 'description': 'Ice cream + Drink for ₹150'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Offers & Specials"),
        backgroundColor: Colors.pinkAccent,
      ),
      body: offers.isEmpty
          ? const Center(
              child: Text("No offers available at the moment 🎉",
                  style: TextStyle(fontSize: 18)),
            )
          : ListView.builder(
              itemCount: offers.length,
              itemBuilder: (context, index) {
                final offer = offers[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    leading: const Icon(Icons.local_offer, color: Colors.pinkAccent),
                    title: Text(offer['title']!),
                    subtitle: Text(offer['description']!),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      // TODO: Navigate to offer details
                    },
                  ),
                );
              },
            ),
    );
  }
}
