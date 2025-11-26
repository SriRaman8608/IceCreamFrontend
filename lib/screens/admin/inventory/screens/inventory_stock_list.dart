import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../models/product_model.dart';
import '../../../../models/stock_history_model.dart';
import '../widgets/stock_card.dart';
import 'add_stock_popup.dart';

class InventoryStockList extends StatefulWidget {
  const InventoryStockList({super.key});

  @override
  State<InventoryStockList> createState() => _InventoryStockListState();
}

class _InventoryStockListState extends State<InventoryStockList> {
  final Box<ProductModel> productBox = Hive.box<ProductModel>('products');
  final Box<StockHistoryModel> historyBox =
      Hive.box<StockHistoryModel>('stock_history');

  void _addStock(ProductModel p) async {
    await showDialog(context: context, builder: (_) => AddStockPopup(product: p));
    setState(() {});
  }

  void _viewHistory(ProductModel p) {
    final entries = historyBox.values
        .where((h) => h.productId == p.id)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    showModalBottomSheet(
      context: context,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        builder: (context, scroll) => ListView.builder(
          controller: scroll,
          itemCount: entries.length,
          itemBuilder: (_, i) {
            final e = entries[i];
            return ListTile(
              leading: Icon(
                e.change > 0 ? Icons.add : Icons.remove,
                color: e.change > 0 ? Colors.green : Colors.red,
              ),
              title: Text("${e.change > 0 ? "+" : ""}${e.change}"),
              subtitle: Text(e.note),
              trailing: Text(
                "${e.timestamp.day}/${e.timestamp.month}/${e.timestamp.year}",
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: productBox.listenable(),
      builder: (context, Box<ProductModel> box, _) {
        if (box.isEmpty) {
          return const Center(child: Text("No products yet"));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: box.length,
          itemBuilder: (_, index) {
            final p = box.getAt(index)!;
            return StockCard(
              product: p,
              onAddStock: () => _addStock(p),
              onViewHistory: () => _viewHistory(p),
            );
          },
        );
      },
    );
  }
}
