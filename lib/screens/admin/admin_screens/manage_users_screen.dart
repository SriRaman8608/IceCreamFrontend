import 'dart:io';
import 'package:flutter/material.dart';
import 'package:open_file/open_file.dart';
import '../../admin/admin_screens/user_service.dart';
import '../../admin/admin_screens/admin_dashboard.dart';
import '../widgets/add_user_popup.dart';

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

  void _addUser() {
    showDialog(
      context: context,
      builder: (_) => AddUserPopup(
        onSubmit: (data) async {
          await UserService.addUser(
            name: data["name"],
            email: data["email"],
            phone: data["phone"],
            password: data["password"],
            role: data["role"],
            salary: data["salary"],
            location: data["location"],
            joiningDate: data["joiningDate"],
            photoPath: data["photoPath"],
            aadharPath: data["aadharPath"],
            createdAt: DateTime.now(),
          );
          _loadUsers();
          Navigator.pop(context);
        },
      ),
    );
  }

  void _editUser(int index) {
    showDialog(
      context: context,
      builder: (_) => AddUserPopup(
        initialData: users[index],
        onSubmit: (data) async {
          await UserService.updateUser(
            index,
            name: data["name"],
            email: data["email"],
            phone: data["phone"],
            password: data["password"],
            role: data["role"],
            salary: data["salary"],
            location: data["location"],
            joiningDate: data["joiningDate"],
            photoPath: data["photoPath"],
            aadharPath: data["aadharPath"],
          );
          _loadUsers();
          Navigator.pop(context);
        },
      ),
    );
  }

  Future<void> _deleteUser(int index) async {
    await UserService.deleteUser(index);
    _loadUsers();
  }

  void _openFile(String? path) {
    if (path != null && path.isNotEmpty && File(path).existsSync()) {
      OpenFile.open(path);
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("File not found")));
    }
  }

  String _formatDate(dynamic date) {
    if (date == null) return "-";
    try {
      DateTime dt = date is DateTime ? date : DateTime.parse(date);
      return "${dt.day}/${dt.month}/${dt.year}";
    } catch (_) {
      return "-";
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

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.pinkAccent,
        onPressed: _addUser,
        child: const Icon(Icons.add),
      ),

      body: users.isEmpty
          ? const Center(child: Text("No employees available"))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: users.length,
              itemBuilder: (context, index) {
                final u = users[index];

                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundImage: (u['photoPath'] != null &&
                              u['photoPath'].toString().isNotEmpty)
                          ? FileImage(File(u['photoPath']))
                          : null,
                      child: (u['photoPath'] == null ||
                              u['photoPath'].toString().isEmpty)
                          ? const Icon(Icons.person)
                          : null,
                    ),
                    title: Text(u['name']),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Role: ${u['role']}"),
                        Text("Salary: ₹${u['salary']}"),
                        Text("Location: ${u['location']}"),
                        Text("Joining: ${_formatDate(u['joiningDate'])}"),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.picture_as_pdf,
                              color: Colors.orange),
                          onPressed: () => _openFile(u['aadharPath']),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _editUser(index),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteUser(index),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
