import 'package:hive/hive.dart';

part 'stock_history_model.g.dart';

@HiveType(typeId: 3)
class StockHistoryModel extends HiveObject {
  @HiveField(0)
  String productId; // matches ProductModel.id

  @HiveField(1)
  int change; // +ve for added, -ve for deducted

  @HiveField(2)
  DateTime timestamp;

  @HiveField(3)
  String note;

  StockHistoryModel({
    required this.productId,
    required this.change,
    required this.timestamp,
    this.note = '',
  });

  // Optional: convenience getter
  int get quantity => change;
}
