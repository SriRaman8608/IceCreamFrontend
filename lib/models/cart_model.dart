import 'package:hive/hive.dart';

part 'cart_model.g.dart';

@HiveType(typeId: 2)
class CartModel extends HiveObject {
  @HiveField(0)
  final String productId; // matches ProductModel.id

  @HiveField(1)
  final String name;

  @HiveField(2)
  final double price;

  @HiveField(3)
  int quantity; // mutable for updating cart quantity

  CartModel({
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
  });

  /// Increase quantity
  void increment(int count) {
    quantity += count;
    save();
  }

  /// Decrease quantity
  void decrement(int count) {
    quantity = (quantity - count).clamp(0, quantity);
    save();
  }

  /// Total price for this item
  double get totalPrice => price * quantity;
}
