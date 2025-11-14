import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../models/cart_model.dart';
import '../../../models/bulk_order_model.dart';
// import '../../../models/order_model.dart';
import 'customer_menu_screen.dart';
import 'customer_order_screen.dart';
import 'customer_notify_screen.dart';
import 'customer_profile_screen.dart';
import 'customer_offers_screen.dart';
import 'customer_favorites_screen.dart';

class CustomerDashboard extends StatefulWidget {
  final String customerName;
  final String email;

  const CustomerDashboard({
    super.key,
    required this.customerName,
    required this.email,
  });

  @override
  State<CustomerDashboard> createState() => _CustomerDashboardState();
}

class _CustomerDashboardState extends State<CustomerDashboard> {
  int _selectedIndex = 0;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();

    // Initialize screens dynamically
    _screens = [
      const CustomerMenuScreen(),
      CustomerOrderScreen(customerName: widget.customerName),
      const CustomerOffersScreen(),
      const CustomerNotifyScreen(),
      CustomerProfileScreen(
        name: widget.customerName,
        email: widget.email,
        onTabChange: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // -----------------------------
  // BULK ORDER DIALOG
  // -----------------------------
  void _openBulkOrderDialog(BuildContext context) {
    final nameController = TextEditingController(text: widget.customerName);
    final contactController = TextEditingController();
    final quantityController = TextEditingController();
    final noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Bulk Order Request 🎉"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: "Full Name"),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: contactController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: "Contact Number"),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: quantityController,
                keyboardType: TextInputType.text,
                decoration: const InputDecoration(
                    labelText: "Estimated Quantity (e.g., 10 Litres or 50 Cups)"),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: noteController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: "Occasion / Notes"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.pinkAccent),
            onPressed: () {
              final name = nameController.text.trim();
              final contact = contactController.text.trim();
              final quantity = quantityController.text.trim();
              final notes = noteController.text.trim();

              if (name.isEmpty || contact.isEmpty || quantity.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Please fill name, contact & quantity")),
                );
                return;
              }

              final Box<BulkOrderModel> bulkBox =
                  Hive.box<BulkOrderModel>('bulk_orders');

              final order = BulkOrderModel(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                customerName: name,
                contact: contact,
                quantity: quantity,
                notes: notes,
                status: 'Pending',
                createdAt: DateTime.now(),
              );

              bulkBox.add(order);

              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text("Bulk order submitted — admin will review it.")),
              );
            },
            child: const Text("Submit"),
          ),
        ],
      ),
    );
  }

  // -----------------------------
  // CART SCREEN
  // -----------------------------
  void _openCartScreen(BuildContext context) {
    final Box<CartModel> cartBox = Hive.box<CartModel>('cart');

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: const Text("My Cart"),
            backgroundColor: Colors.pinkAccent,
          ),
          body: ValueListenableBuilder(
            valueListenable: cartBox.listenable(),
            builder: (context, Box<CartModel> box, _) {
              final cartItems = box.values.toList();
              if (cartItems.isEmpty) {
                return const Center(
                  child: Text("Your cart is empty 🛒",
                      style: TextStyle(fontSize: 18)),
                );
              }

              double totalAmount = 0;
              for (var item in cartItems) {
                totalAmount += item.price * item.quantity;
              }

              return Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      itemCount: cartItems.length,
                      itemBuilder: (context, index) {
                        final item = cartItems[index];
                        return ListTile(
                          title: Text(item.name),
                          subtitle: Text(
                              "₹${item.price.toStringAsFixed(2)} x ${item.quantity}"),
                          trailing: Text(
                              "₹${(item.price * item.quantity).toStringAsFixed(2)}"),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("Total",
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                            Text("₹${totalAmount.toStringAsFixed(2)}",
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.pinkAccent,
                            minimumSize: const Size(double.infinity, 50),
                          ),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      "Payment Successful! 🎉 Thank you for your order.")),
                            );
                            cartBox.clear();
                            Navigator.pop(context);
                          },
                          child: const Text("Pay Now",
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // -----------------------------
  // MAIN UI
  // -----------------------------
  @override
  Widget build(BuildContext context) {
    final Box<CartModel> cartBox = Hive.box<CartModel>('cart');

    return Scaffold(
      appBar: AppBar(
        title: Text("Welcome, ${widget.customerName}"),
        backgroundColor: Colors.pinkAccent,
        actions: [
          IconButton(
            tooltip: 'Bulk Order (Parties / Functions)',
            icon: const Icon(Icons.cake_rounded),
            onPressed: () => _openBulkOrderDialog(context),
          ),
          IconButton(
            tooltip: 'Favorites / Wishlist',
            icon: const Icon(Icons.favorite),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CustomerFavoritesScreen()),
              );
            },
          ),
          ValueListenableBuilder(
            valueListenable: cartBox.listenable(),
            builder: (context, Box<CartModel> box, _) {
              final itemCount = box.length;
              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.shopping_cart_outlined),
                    onPressed: () => _openCartScreen(context),
                  ),
                  if (itemCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$itemCount',
                          style: const TextStyle(
                            color: Colors.pinkAccent,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.pinkAccent,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_bag), label: "Orders"),
          BottomNavigationBarItem(icon: Icon(Icons.local_offer), label: "Offers"),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: "Notify"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}
