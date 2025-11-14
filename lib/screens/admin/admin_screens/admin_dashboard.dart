import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../../../widgets/app_drawer.dart';
import 'manage_users_screen.dart';
import 'inventory_screen.dart';
import 'admin_orders_screen.dart';
import 'settings_screen.dart';
import 'reports_screen.dart';
import '../admin_screens/reveiws_screen.dart';
import 'accounts_screen.dart';
import '../widgets/app_theme.dart';

class AdminDashboard extends StatefulWidget {
  final String adminName;
  const AdminDashboard({super.key, required this.adminName});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  late Box userBox;

  @override
  void initState() {
    super.initState();
    userBox = Hive.box('users');
    userBox.watch().listen((_) => setState(() {}));
  }

  // Card colors for variety
  final List<Color> cardColors = [
    Colors.pinkAccent,
    Colors.orangeAccent,
    Colors.green,
    Colors.blueAccent,
    Colors.purpleAccent,
    Colors.teal,
    Colors.indigo,
  ];

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> cards = [
      {
        'title': 'Manage Users',
        'icon': Icons.people,
        'screen': ManageUsersScreen(adminName: widget.adminName),
      },
      {
        'title': 'Reports',
        'icon': Icons.bar_chart,
        'screen': ReportsScreen(adminName: widget.adminName),
      },
      {
        'title': 'Read Reviews',
        'icon': Icons.reviews,
        'screen': ReviewsScreen(adminName: widget.adminName),
      },
      {
        'title': 'Accounts',
        'icon': Icons.account_balance,
        'screen': AccountsScreen(adminName: widget.adminName),
      },
      {
        'title': 'Inventory',
        'icon': Icons.inventory,
        'screen': InventoryScreen(adminName: widget.adminName),
      },
      {
        'title': 'Orders',
        'icon': Icons.shopping_bag,
        'screen': AdminOrdersScreen(),
      },
      {
        'title': 'Settings',
        'icon': Icons.settings,
        'screen': SettingsScreen(adminName: widget.adminName),
      },
    ];

    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: appTheme.backgroundColor,
        appBar: AppBar(
          title: const Text("Admin Dashboard"),
          backgroundColor: appTheme.primaryColor,
        ),
        drawer: AppDrawer(role: 'admin', userName: widget.adminName),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: GridView.builder(
            itemCount: cards.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.1,
            ),
            itemBuilder: (context, index) {
              final card = cards[index];
              final color = cardColors[index % cardColors.length];

              return GestureDetector(
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => card['screen'] as Widget),
                  );
                  setState(() {});
                },
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 1.0, end: 1.0),
                  duration: const Duration(milliseconds: 100),
                  builder: (context, scale, child) {
                    return Transform.scale(
                      scale: scale,
                      child: child,
                    );
                  },
                  child: Card(
                    color: color,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 8,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => card['screen'] as Widget),
                        );
                        setState(() {});
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(card['icon'] as IconData,
                              size: 40, color: Colors.white),
                          const SizedBox(height: 10),
                          Text(
                            card['title'] as String,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                          if (card['title'] == 'Manage Users' &&
                              userBox.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text('${userBox.values.length} users',
                                  style: const TextStyle(
                                      color: Colors.white70, fontSize: 12)),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
