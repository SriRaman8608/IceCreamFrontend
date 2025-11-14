import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';

class AddUserForm extends StatefulWidget {
  final Function({
    String? photoPath,
    String? aadharPath,
    required String name,
    required String email,
    required String username,
    required String password,
    required String role,
  }) onAddUser;
  final List<String> roles;
  final bool showUsernamePassword;
  final Map<String, dynamic>? initialData;

  const AddUserForm({
    super.key,
    required this.onAddUser,
    required this.roles,
    required this.showUsernamePassword,
    this.initialData,
  });

  @override
  State<AddUserForm> createState() => _AddUserFormState();
}

class _AddUserFormState extends State<AddUserForm> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _selectedRole;
  File? _photoFile;
  File? _aadharFile;

  @override
  void initState() {
    super.initState();
    if (widget.roles.isNotEmpty) _selectedRole = widget.roles[0];

    if (widget.initialData != null) {
      _nameController.text = widget.initialData!['name'] ?? '';
      _emailController.text = widget.initialData!['email'] ?? '';
      _usernameController.text = widget.initialData!['username'] ?? '';
      _passwordController.text = widget.initialData!['password'] ?? '';
      _selectedRole = widget.initialData!['role'];
      _photoFile = widget.initialData!['photoPath'] != null
          ? File(widget.initialData!['photoPath'])
          : null;
      _aadharFile = widget.initialData!['aadharPath'] != null
          ? File(widget.initialData!['aadharPath'])
          : null;
    }
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _photoFile = File(pickedFile.path));
    }
  }

  Future<void> _pickAadhar() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() => _aadharFile = File(result.files.first.path!));
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate() && _selectedRole != null) {
      widget.onAddUser(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        username: widget.showUsernamePassword
            ? _usernameController.text.trim()
            : _emailController.text.trim(),
        password: widget.showUsernamePassword
            ? _passwordController.text.trim()
            : '1234',
        role: _selectedRole!,
        photoPath: _photoFile?.path,
        aadharPath: _aadharFile?.path,
      );

      // Clear fields
      _nameController.clear();
      _emailController.clear();
      _usernameController.clear();
      _passwordController.clear();
      setState(() {
        _selectedRole = widget.roles[0];
        _photoFile = null;
        _aadharFile = null;
      });
    }
  }

  Widget _filePickerCard({required String title, File? file, required VoidCallback onPick, IconData icon = Icons.upload_file}) {
    return Expanded(
      child: GestureDetector(
        onTap: onPick,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: Colors.pinkAccent.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 28),
              const SizedBox(height: 8),
              Text(
                file != null ? "Uploaded" : title,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(vertical: 12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Text(
                "Add / Edit Employee",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.pinkAccent.shade700),
              ),
              const SizedBox(height: 16),

              // Name & Email
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Enter name' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Enter email' : null,
              ),
              const SizedBox(height: 12),

              // Username & Password
              if (widget.showUsernamePassword) ...[
                TextFormField(
                  controller: _usernameController,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    prefixIcon: Icon(Icons.account_circle),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => v == null || v.isEmpty ? 'Enter username' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    prefixIcon: Icon(Icons.lock),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => v == null || v.length < 4 ? 'Password too short' : null,
                ),
                const SizedBox(height: 12),
              ],

              // Role Dropdown
              DropdownButtonFormField<String>(
                value: _selectedRole,
                items: widget.roles
                    .map((role) => DropdownMenuItem(value: role, child: Text(role)))
                    .toList(),
                onChanged: (value) => setState(() => _selectedRole = value),
                decoration: const InputDecoration(
                  labelText: 'Role',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.assignment_ind),
                ),
              ),
              const SizedBox(height: 16),

              // File pickers
              Row(
                children: [
                  _filePickerCard(title: "Upload Photo", file: _photoFile, onPick: _pickPhoto, icon: Icons.photo),
                  const SizedBox(width: 12),
                  _filePickerCard(title: "Upload Aadhar", file: _aadharFile, onPick: _pickAadhar, icon: Icons.file_present),
                ],
              ),
              const SizedBox(height: 20),

              // Submit button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pinkAccent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text("Add Employee", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
