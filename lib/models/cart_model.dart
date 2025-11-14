import 'package:hive/hive.dart';
part 'cart_model.g.dart';

@HiveType(typeId: 2)
class CartModel extends HiveObject {
  @HiveField(0)
  final String productId;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final double price;

  @HiveField(3)
  int quantity; // <-- now non-final for updating quantity

  CartModel({
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
  });
}
