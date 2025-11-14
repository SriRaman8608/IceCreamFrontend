import 'package:hive/hive.dart';

part 'task_model.g.dart';

@HiveType(typeId: 0)
class TaskModel extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  String description;

  @HiveField(2)
  String assignedTo;

  @HiveField(3)
  String supervisor;

  @HiveField(4)
  DateTime? deadline; // <-- Make nullable

  @HiveField(5)
  String status;

  @HiveField(6)
  String remark;

  TaskModel({
    required this.title,
    required this.description,
    required this.assignedTo,
    required this.supervisor,
    this.deadline,
    required this.status,
    required this.remark,
  });
}
