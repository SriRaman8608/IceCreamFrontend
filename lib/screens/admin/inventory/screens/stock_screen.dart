// A simple wrapper screen for stock used by InventorySplitScreen
import 'package:flutter/material.dart';
import 'inventory_stock_list.dart';

class StockScreen extends StatelessWidget {
  const StockScreen({super.key});

  // helper for InventoryScreen to open an "add stock" modal for a product selection
  static Future<void> showAddStockSelector(BuildContext ctx, void Function(String id) onSelect) async {
    // This is intentionally simple; InventoryScreen uses its own selection UI
    // Provided for backward compatibility
    return Future.value();
  }

  @override
  Widget build(BuildContext context) {
    return const InventoryStockList();
  }
}
