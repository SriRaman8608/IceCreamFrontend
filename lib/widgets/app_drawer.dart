import 'package:flutter/material.dart';
import '../screens/auth/login_screen.dart';

// Admin Screens
import '../screens/admin/admin_screens/admin_dashboard.dart';
import '../screens/admin/admin_screens/accounts_screen.dart';
import '../screens/admin/admin_screens/inventory_screen.dart';
import '../screens/admin/admin_screens/manage_users_screen.dart';
// import '../screens/admin/admin_screens/admin_orders_screen.dart';
import '../screens/admin/admin_screens/reveiws_screen.dart';
import '../screens/admin/admin_screens/settings_screen.dart';
import '../screens/admin/admin_screens/reports_screen.dart' as admin;

// Supervisor Screens
import '../screens/supervisor/supervisor_dashboard.dart';
import '../screens/supervisor/assign_task_screen.dart';
import '../screens/supervisor/reports_screen.dart';
import '../screens/supervisor/staff_list_screen.dart';

// Staff Screens
import '../screens/staff/staff_dashboard.dart';

// Accountant Screens
import '../screens/accountant/accountant_dashboard.dart';
import '../screens/accountant/transactions_screen.dart';
import '../screens/accountant/expenses_screen.dart';
import '../screens/accountant/reports_screen.dart' as accountant;
import '../screens/accountant/salary_screen.dart';

class AppDrawer extends StatelessWidget {
  final String role;
  final String? userName;

  const AppDrawer({super.key, required this.role, this.userName});

  @override
  Widget build(BuildContext context) {
    final title =
        "IceCream ${role.isNotEmpty ? role[0].toUpperCase() + role.substring(1) : ''}";

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: Colors.pinkAccent),
            child: Text(
              userName != null ? "$title\n$userName" : title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ..._buildMenuItems(context),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text("Logout"),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false, // Remove all previous routes
              );
            },
          ),
        ],
      ),
    );
  }

  List<Widget> _buildMenuItems(BuildContext context) {
    switch (role.toLowerCase()) {
      // ✅ ADMIN
      case 'admin':
        final adminName = userName ?? 'Admin';
        return [
          _menuItem(
            context,
            Icons.dashboard,
            "Dashboard",
            AdminDashboard(adminName: adminName),
            isDashboard: true,
          ),
          _menuItem(
            context,
            Icons.people,
            "Manage Employees",
            ManageUsersScreen(adminName: adminName),
          ),
          _menuItem(
            context,
            Icons.bar_chart,
            "Reports",
            admin.ReportsScreen(adminName: adminName),
          ),
          _menuItem(
            context,
            Icons.reviews,
            "Read Reviews",
            ReviewsScreen(adminName: adminName),
          ),
          _menuItem(
            context,
            Icons.account_balance,
            "Accounts",
            AccountsScreen(adminName: adminName),
          ),
          _menuItem(
            context,
            Icons.inventory,
            "Inventory",
            InventoryScreen(adminName: adminName),
          ),
          // _menuItem(context, Icons.shopping_bag, "Orders",
          //     OrdersScreen(adminName: adminName)),
          _menuItem(
            context,
            Icons.settings,
            "Settings",
            SettingsScreen(adminName: adminName),
          ),
        ];

      // ✅ SUPERVISOR
      case 'supervisor':
        if (userName == null)
          return [const ListTile(title: Text("No supervisor selected"))];
        return [
          _menuItem(
            context,
            Icons.dashboard,
            "Dashboard",
            SupervisorDashboard(supervisorName: userName!),
            isDashboard: true,
          ),
          _menuItem(
            context,
            Icons.task_alt,
            "Assign Tasks",
            AssignTaskScreen(supervisorName: userName!),
          ),
          _menuItem(
            context,
            Icons.bar_chart,
            "Reports",
            ReportsScreen(supervisorName: userName!),
          ),
          _menuItem(
            context,
            Icons.people_alt,
            "Staff List",
            StaffListScreen(supervisorName: userName!),
          ),
        ];

      // ✅ STAFF
      case 'staff':
        if (userName == null)
          return [const ListTile(title: Text("No staff selected"))];
        return [
          _menuItem(
            context,
            Icons.task,
            "My Tasks",
            const StaffDashboard(),
            isDashboard: true,
          ),
          _menuItem(
            context,
            Icons.schedule,
            "Work Schedule",
            const StaffDashboard(),
          ),
        ];

      // ✅ ACCOUNTANT
      case 'accountant':
        final accName = userName ?? 'Accountant';
        return [
          _menuItem(
            context,
            Icons.dashboard,
            "Dashboard",
            const AccountantDashboard(),
            isDashboard: true,
          ),
          _menuItem(
            context,
            Icons.swap_horiz,
            "Transactions",
            const TransactionsScreen(),
          ),
          _menuItem(
            context,
            Icons.money_off,
            "Expenses",
            const ExpensesScreen(),
          ),
          _menuItem(
            context,
            Icons.bar_chart,
            "Reports",
            const accountant.ReportsScreen(),
          ),
          _menuItem(
            context,
            Icons.account_balance_wallet,
            "Salary",
            const SalaryScreen(),
          ),
        ];

      default:
        return const [ListTile(title: Text("No Menu Available"))];
    }
  }

  Widget _menuItem(
    BuildContext context,
    IconData icon,
    String title,
    Widget screen, {
    bool isDashboard = false,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.pinkAccent),
      title: Text(title),
      onTap: () {
        Navigator.pop(context);
        if (isDashboard) {
          // Replace current stack for dashboards to prevent going back
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => screen),
            (route) => false,
          );
        } else {
          // Push normally for sub-screens
          Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
        }
      },
    );
  }
}
