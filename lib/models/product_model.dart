import 'package:hive/hive.dart';

part 'product_model.g.dart';

@HiveType(typeId: 2)
class ProductModel extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  String category;

  @HiveField(2)
  double price;

  @HiveField(3)
  String imageUrl; // optional

  @HiveField(4)
  String description;

  ProductModel({
    required this.name,
    required this.category,
    required this.price,
    required this.imageUrl,
    required this.description,
  });
}
