import 'dart:io';
import 'package:flutter/material.dart';
import 'package:open_file/open_file.dart'; // To open PDF/image
import 'package:path/path.dart' as path;

class UserList extends StatelessWidget {
  final List<Map<String, dynamic>> users;
  final Function(int) onRemoveUser;
  final Function(int, Map<String, dynamic>) onEditUser;

  const UserList({
    super.key,
    required this.users,
    required this.onRemoveUser,
    required this.onEditUser,
  });

  @override
  Widget build(BuildContext context) {
    if (users.isEmpty) {
      return const Center(child: Text("No users found."));
    }

    return ListView.builder(
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            leading: CircleAvatar(
              radius: 25,
              backgroundImage: user['photoPath'] != null
                  ? FileImage(File(user['photoPath']))
                  : null,
              child: user['photoPath'] == null
                  ? const Icon(Icons.person, size: 30)
                  : null,
            ),
            title: Text(user['name'] ?? 'Unnamed'),
            subtitle: Text(user['role'] ?? ''),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Aadhar preview button
                if (user['aadharPath'] != null)
                  IconButton(
                    icon: const Icon(Icons.badge, color: Colors.orange),
                    onPressed: () async {
                      final file = File(user['aadharPath']);
                      if (await file.exists()) {
                        OpenFile.open(file.path);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("File not found")),
                        );
                      }
                    },
                  ),
                // Edit button
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () => onEditUser(index, user),
                ),
                // Delete button
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => onRemoveUser(index),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
