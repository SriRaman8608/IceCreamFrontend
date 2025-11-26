import 'package:flutter/material.dart';
import '../../widgets/app_drawer.dart';
import 'transactions_screen.dart';
import 'expenses_screen.dart';
import 'reports_screen.dart';
import 'salary_screen.dart';

class AccountantDashboard extends StatelessWidget {
  const AccountantDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final cards = [
      {
        'title': 'Transactions',
        'icon': Icons.swap_horiz,
        'screen': const TransactionsScreen(), // ✅ Updated
      },
      {
        'title': 'Expenses',
        'icon': Icons.money_off,
        'screen': const ExpensesScreen(),
      },
      {
        'title': 'Reports',
        'icon': Icons.bar_chart,
        'screen': const ReportsScreen(userName: '',),
      },
      {
        'title': 'Salary',
        'icon': Icons.account_balance_wallet,
        'screen': const SalaryScreen(),
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Accountant Dashboard"),
        backgroundColor: Colors.pinkAccent,
      ),
      drawer: const AppDrawer(role: 'accountant'),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.builder(
          itemCount: cards.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemBuilder: (context, index) {
            final card = cards[index];
            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => card['screen'] as Widget),
                );
              },
              child: Card(
                color: Colors.pinkAccent.shade100,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 4,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(card['icon'] as IconData, size: 40, color: Colors.white),
                    const SizedBox(height: 10),
                    Text(
                      card['title'] as String,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
