import 'package:hive/hive.dart';
part 'bulk_order_model.g.dart';

@HiveType(typeId: 3)
class BulkOrderModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String customerName;

  @HiveField(2)
  final String contact;

  @HiveField(3)
  final String quantity;

  @HiveField(4)
  String notes; // note/notes field

  @HiveField(5)
  String status; // 'Pending', 'Approved', 'Completed'

  @HiveField(6)
  final DateTime createdAt;

  BulkOrderModel({
    required this.id,
    required this.customerName,
    required this.contact,
    required this.quantity,
    this.notes = '',
    this.status = 'Pending',
    required this.createdAt,
  });
}
