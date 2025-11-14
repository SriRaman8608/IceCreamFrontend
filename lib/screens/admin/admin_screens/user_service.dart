import 'package:hive_flutter/hive_flutter.dart';

class UserService {
  static final _userBox = Hive.box('users');

  static Future<List<Map<String, dynamic>>> getUsers() async {
    return _userBox.values.map((u) => Map<String, dynamic>.from(u)).toList();
  }

  static Future<void> addUser({
    required String name,
    required String email,
    required String username,
    required String password,
    required String role,
    String? photoPath,
    String? aadharPath,
  }) async {
    await _userBox.add({
      'name': name,
      'email': email,
      'username': username,
      'password': password,
      'role': role.toLowerCase(),
      'photoPath': photoPath ?? '',
      'aadharPath': aadharPath ?? '',
    });
  }

  static Future<void> updateUser(
    int index, {
    String? name,
    String? email,
    String? username,
    String? password,
    String? role,
    String? photoPath,
    String? aadharPath,
  }) async {
    final key = _userBox.keyAt(index);
    final user = Map<String, dynamic>.from(_userBox.get(key));

    if (name != null) user['name'] = name;
    if (email != null) user['email'] = email;
    if (username != null) user['username'] = username;
    if (password != null) user['password'] = password;
    if (role != null) user['role'] = role.toLowerCase();
    if (photoPath != null) user['photoPath'] = photoPath;
    if (aadharPath != null) user['aadharPath'] = aadharPath;

    await _userBox.put(key, user);
  }

  static Future<void> deleteUser(int index) async {
    final key = _userBox.keyAt(index);
    await _userBox.delete(key);
  }
}
