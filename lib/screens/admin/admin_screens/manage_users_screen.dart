import 'dart:io';
import 'package:flutter/material.dart';
import '../widgets/add_user_form.dart';
// ignore: unused_import
import '../widgets/user_list.dart';
import '../admin_screens/user_service.dart';
import 'admin_dashboard.dart';
import 'package:open_file/open_file.dart';

class ManageUsersScreen extends StatefulWidget {
  final String adminName;
  const ManageUsersScreen({super.key, required this.adminName});

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  List<Map<String, dynamic>> users = [];

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    users = await UserService.getUsers();
    setState(() {});
  }

  Future<void> _addUser({
    required String name,
    required String email,
    required String username,
    required String password,
    required String role,
    String? photoPath,
    String? aadharPath,
  }) async {
    await UserService.addUser(
      name: name,
      email: email,
      username: username,
      password: password,
      role: role,
      photoPath: photoPath,
      aadharPath: aadharPath,
    );
    _loadUsers();
  }

  // ignore: unused_element
  Future<void> _updateUser(
    int index, {
    required String name,
    required String email,
    required String username,
    required String password,
    required String role,
    String? photoPath,
    String? aadharPath,
  }) async {
    await UserService.updateUser(
      index,
      name: name,
      email: email,
      username: username,
      password: password,
      role: role,
      photoPath: photoPath,
      aadharPath: aadharPath,
    );
    _loadUsers();
  }

  Future<void> _deleteUser(int index) async {
    await UserService.deleteUser(index);
    _loadUsers();
  }

  void _previewFile(String? path) {
    if (path != null && path.isNotEmpty && File(path).existsSync()) {
      OpenFile.open(path);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("File not available")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Employees"),
        backgroundColor: Colors.pinkAccent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => AdminDashboard(adminName: widget.adminName),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Add/Edit User Form
            AddUserForm(
              roles: ['admin', 'supervisor', 'staff', 'accountant'],
              showUsernamePassword: true,
              onAddUser: ({
                required name,
                required email,
                required username,
                required password,
                required role,
                photoPath,
                aadharPath,
              }) =>
                  _addUser(
                name: name,
                email: email,
                username: username,
                password: password,
                role: role,
                photoPath: photoPath,
                aadharPath: aadharPath,
              ),
            ),
            const SizedBox(height: 20),

            // Users List
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundImage: user['photoPath'] != null
                          ? FileImage(File(user['photoPath']))
                          : null,
                      child: user['photoPath'] == null
                          ? const Icon(Icons.person)
                          : null,
                    ),
                    title: Text(user['name'] ?? 'Unnamed'),
                    subtitle: Text(user['role'] ?? ''),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Preview Aadhar
                        if (user['aadharPath'] != null)
                          IconButton(
                            icon: const Icon(Icons.picture_as_pdf, color: Colors.blueAccent),
                            onPressed: () => _previewFile(user['aadharPath']),
                          ),
                        // Delete User
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteUser(index),
                        ),
                      ],
                    ),
                    onTap: () {
                      // Optional: edit user functionality
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
