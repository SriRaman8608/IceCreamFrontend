import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0) // Make sure typeId is unique across models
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
  String password; // Later we will hash this

  @HiveField(4)
  UserRole role;

  @HiveField(5)
  DateTime createdAt;

  UserModel({
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
    required this.role,
    required this.createdAt,
  });
}
