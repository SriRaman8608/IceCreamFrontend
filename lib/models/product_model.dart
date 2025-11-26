import 'package:hive/hive.dart';

part 'product_model.g.dart';

@HiveType(typeId: 2)
class ProductModel extends HiveObject {
  @HiveField(0)
  String id; // Unique string ID

  @HiveField(1)
  String name;

  @HiveField(2)
  String category;

  @HiveField(3)
  double price;

  @HiveField(4)
  String? imageUrl;

  @HiveField(5)
  String description;

  @HiveField(6)
  int stock;

  @HiveField(7)
  int lowStockThreshold;

  ProductModel({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    this.imageUrl,
    required this.description,
    this.stock = 0,
    this.lowStockThreshold = 5,
  });
}
