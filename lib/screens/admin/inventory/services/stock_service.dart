import 'package:hive/hive.dart';
import '../../../../models/stock_history_model.dart';
import '../../../../models/product_model.dart';

class StockService {
  static Box<StockHistoryModel> get _historyBox => Hive.box<StockHistoryModel>('stock_history');
  static Box<ProductModel> get _productBox => Hive.box<ProductModel>('products');

  static Future<void> addStock(String productId, int qty, {String note = ''}) async {
    // find product
    final product = _productBox.values.firstWhere((p) => p.id == productId, orElse: () => null as ProductModel);
    if (product == null) return;
    product.stock += qty;
    await product.save();

    final entry = StockHistoryModel(
      productId: productId,
      change: qty,
      timestamp: DateTime.now(),
      note: note,
    );
    await _historyBox.add(entry);
  }

  static Future<void> deductStock(String productId, int qty, {String note = ''}) async {
    final product = _productBox.values.firstWhere((p) => p.id == productId, orElse: () => null as ProductModel);
    if (product == null) return;
    product.stock -= qty;
    if (product.stock < 0) product.stock = 0;
    await product.save();

    final entry = StockHistoryModel(
      productId: productId,
      change: -qty,
      timestamp: DateTime.now(),
      note: note,
    );
    await _historyBox.add(entry);
  }

  static List<StockHistoryModel> historyFor(String productId) {
    return _historyBox.values.where((h) => h.productId == productId).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }
}
