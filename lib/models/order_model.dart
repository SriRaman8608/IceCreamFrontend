import 'package:hive/hive.dart';

part 'order_model.g.dart';

@HiveType(typeId: 3)
class OrderModel extends HiveObject {
  @HiveField(0)
  final String customerName;

  @HiveField(1)
  final String contact;

  @HiveField(2)
  final List<OrderItem> items; // List of products and quantities

  @HiveField(3)
  final double totalAmount;

  @HiveField(4)
  final DateTime createdAt;

  @HiveField(5)
  final String status; // e.g., "Pending", "Approved", "Completed"

  OrderModel({
    required this.customerName,
    required this.contact,
    required this.items,
    required this.totalAmount,
    required this.createdAt,
    this.status = "Pending",
  });
}

@HiveType(typeId: 4)
class OrderItem extends HiveObject {
  @HiveField(0)
  final String productId;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final double price;

  @HiveField(3)
  final int quantity;

  OrderItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
  });
}
