import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
enum UserRole {
  @HiveField(0)
  admin,
  @HiveField(1)
  supervisor,
  @HiveField(2)
  staff,
  @HiveField(3)
  accountant,
  @HiveField(4)
  customer,
}

@HiveType(typeId: 1)
class UserModel extends HiveObject {
  @HiveField(0)
  String name;
  @HiveField(1)
  String email;
  @HiveField(2)
  String phone;
  @HiveField(3)
  String password;
  @HiveField(4)
  UserRole role;
  @HiveField(5)
  DateTime createdAt;

  // Salary fields
  @HiveField(6)
  double salary;
  @HiveField(7)
  bool salaryCredited; // true if paid for this month
  @HiveField(8)
  DateTime? creditedDate;
  
  // New fields to match UserService logic (manual fields for Hive box, can also add here for typed box)
  @HiveField(9)
  double pendingSalary;
  @HiveField(10)
  String? lastPendingIncrementIso;

  UserModel({
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
    required this.role,
    required this.createdAt,
    this.salary = 0.0,
    this.salaryCredited = false,
    this.creditedDate,
    this.pendingSalary = 0.0,
    this.lastPendingIncrementIso,
  });
}
