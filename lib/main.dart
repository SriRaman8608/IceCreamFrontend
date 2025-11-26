import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

// -------------------------
// Models & Hive Adapters
// -------------------------
import 'models/task_model.dart';
import 'models/product_model.dart';
import 'models/user_model.dart';
import 'models/cart_model.dart';
import 'models/order_model.dart';
import 'models/bulk_order_model.dart';
import 'models/stock_history_model.dart';

// -------------------------
// Screens
// -------------------------
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/admin/admin_screens/admin_orders_screen.dart';
import 'screens/supervisor/supervisor_bulk_orders_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  // -------------------------
  // SAFE REGISTER ADAPTERS (Fully typed)
  // -------------------------
  if (!Hive.isAdapterRegistered(TaskModelAdapter().typeId)) {
    Hive.registerAdapter<TaskModel>(TaskModelAdapter());
  }

  if (!Hive.isAdapterRegistered(ProductModelAdapter().typeId)) {
    Hive.registerAdapter<ProductModel>(ProductModelAdapter());
  }

  if (!Hive.isAdapterRegistered(UserRoleAdapter().typeId)) {
    Hive.registerAdapter<UserRole>(UserRoleAdapter());
  }

  if (!Hive.isAdapterRegistered(UserModelAdapter().typeId)) {
    Hive.registerAdapter<UserModel>(UserModelAdapter());
  }

  if (!Hive.isAdapterRegistered(CartModelAdapter().typeId)) {
    Hive.registerAdapter<CartModel>(CartModelAdapter());
  }

  if (!Hive.isAdapterRegistered(OrderModelAdapter().typeId)) {
    Hive.registerAdapter<OrderModel>(OrderModelAdapter());
  }

  if (!Hive.isAdapterRegistered(BulkOrderModelAdapter().typeId)) {
    Hive.registerAdapter<BulkOrderModel>(BulkOrderModelAdapter());
  }

  if (!Hive.isAdapterRegistered(StockHistoryModelAdapter().typeId)) {
    Hive.registerAdapter<StockHistoryModel>(StockHistoryModelAdapter());
  }

  // -------------------------
  // OPEN BOXES (Only once, typed)
  // -------------------------
  await Hive.openBox('users'); // dynamic user storage
  await Hive.openBox<TaskModel>('tasks');
  await Hive.openBox<ProductModel>('products');
  await Hive.openBox<CartModel>('cart');
  await Hive.openBox<OrderModel>('orders');
  await Hive.openBox<BulkOrderModel>('bulk_orders');
  await Hive.openBox('settings');
  await Hive.openBox<StockHistoryModel>('stock_history');
  await Hive.openBox('reports');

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
        useMaterial3: true,
        colorSchemeSeed: Colors.pink,
      ),
      home: const LoginScreen(),
      routes: {
        '/login': (_) => const LoginScreen(),
        '/signup': (_) => const SignupScreen(),
        '/admin/bulk-orders': (_) => const AdminOrdersScreen(),
        '/supervisor/bulk-orders': (_) => const SupervisorBulkOrdersScreen(),
      },
    );
  }
}
