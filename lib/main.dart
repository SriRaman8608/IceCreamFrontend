import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'models/task_model.dart';
import 'models/product_model.dart';
import 'models/user_model.dart';
import 'models/cart_model.dart';
import 'models/order_model.dart';
import 'models/bulk_order_model.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/admin/admin_screens/admin_orders_screen.dart';
import 'screens/supervisor/supervisor_bulk_orders_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  // -------------------------------
  // Register Hive adapters
  // -------------------------------
  if (!Hive.isAdapterRegistered(TaskModelAdapter().typeId)) {
    Hive.registerAdapter(TaskModelAdapter());
  }
  if (!Hive.isAdapterRegistered(ProductModelAdapter().typeId)) {
    Hive.registerAdapter(ProductModelAdapter());
  }
  if (!Hive.isAdapterRegistered(UserRoleAdapter().typeId)) {
    Hive.registerAdapter(UserRoleAdapter());
  }
  if (!Hive.isAdapterRegistered(UserModelAdapter().typeId)) {
    Hive.registerAdapter(UserModelAdapter());
  }
  if (!Hive.isAdapterRegistered(CartModelAdapter().typeId)) {
    Hive.registerAdapter(CartModelAdapter());
  }
  if (!Hive.isAdapterRegistered(OrderModelAdapter().typeId)) {
    Hive.registerAdapter(OrderModelAdapter());
  }
  if (!Hive.isAdapterRegistered(BulkOrderModelAdapter().typeId)) {
    Hive.registerAdapter(BulkOrderModelAdapter());
  }

  // -------------------------------
  // Open Hive boxes
  // -------------------------------
  await Hive.openBox('users'); // For all users (admin, supervisor, staff)
  await Hive.openBox<TaskModel>('tasks');
  await Hive.openBox<ProductModel>('products');
  await Hive.openBox<CartModel>('cart');
  await Hive.openBox<OrderModel>('orders');
  await Hive.openBox<BulkOrderModel>('bulk_orders');
  await Hive.openBox('settings'); // ✅ New box for profile photo, name, dark mode, etc.

  runApp(const IceCreamApp());
}

class IceCreamApp extends StatelessWidget {
  const IceCreamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IceCream Store 🍦',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.pink,
        useMaterial3: true,
      ),
      home: const LoginScreen(),
      routes: {
        '/login': (_) => const LoginScreen(),
        '/signup': (_) => const SignupScreen(),
        '/admin/bulk-orders': (_) => const AdminOrdersScreen(),
        '/supervisor/bulk-orders': (_) =>
            const SupervisorBulkOrdersScreen(),
      },
    );
  }
}
