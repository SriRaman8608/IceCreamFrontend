import 'package:hive/hive.dart';
import '../../../../models/product_model.dart';

class ProductService {
  static Box<ProductModel> get _box => Hive.box<ProductModel>('products');

  static List<ProductModel> getAll() {
    return _box.values.toList();
  }

  static ProductModel? getById(String id) {
    return _box.values.firstWhere((p) => p.id == id, orElse: () => null as ProductModel);
  }

  static Future<void> addProduct(ProductModel product) async {
    await _box.add(product);
  }

  static Future<void> updateProduct(ProductModel product) async {
    await product.save();
  }

  static Future<void> deleteProductAt(int index) async {
    await _box.deleteAt(index);
  }

  static Future<void> deleteProduct(ProductModel product) async {
    await product.delete();
  }
}
