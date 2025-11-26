import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class AddUserPopup extends StatefulWidget {
  final Function(Map<String, dynamic>) onSubmit;
  final Map<String, dynamic>? initialData;

  const AddUserPopup({super.key, required this.onSubmit, this.initialData});

  @override
  State<AddUserPopup> createState() => _AddUserPopupState();
}

class _AddUserPopupState extends State<AddUserPopup> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController name;
  late TextEditingController username;
  late TextEditingController phone;
  late TextEditingController password;
  late TextEditingController location;
  late TextEditingController salary;

  bool hidePassword = true;
  String selectedRole = "Staff";
  DateTime? joiningDate;

  String? photoPath;
  String? aadharPath;

  @override
  void initState() {
    super.initState();

    final d = widget.initialData;

    name = TextEditingController(text: d?["name"] ?? "");
    username = TextEditingController(text: d?["username"] ?? "");
    phone = TextEditingController(text: d?["phone"] ?? "");
    password = TextEditingController(text: d?["password"] ?? "");
    location = TextEditingController(text: d?["location"] ?? "");
    salary = TextEditingController(text: d?["salary"]?.toString() ?? "");

    selectedRole = d?["role"] ?? "Staff";

    joiningDate = d?["joiningDate"] != null
        ? DateTime.tryParse(d?["joiningDate"])
        : DateTime.now();

    photoPath = d?["photoPath"];
    aadharPath = d?["aadharPath"];
  }

  Future<void> pickFile(bool isPhoto) async {
    final result = await FilePicker.platform.pickFiles();

    if (result != null && result.files.single.path != null) {
      setState(() {
        if (isPhoto) {
          photoPath = result.files.single.path!;
        } else {
          aadharPath = result.files.single.path!;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initialData == null ? "Add User" : "Edit User"),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: name,
                decoration: const InputDecoration(labelText: "Name"),
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),

              // Username field instead of Email
              TextFormField(
                controller: username,
                decoration: const InputDecoration(labelText: "Username"),
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),

              TextFormField(
                controller: phone,
                decoration: const InputDecoration(labelText: "Phone"),
              ),

              // Password with show/hide
              TextFormField(
                controller: password,
                obscureText: hidePassword,
                decoration: InputDecoration(
                  labelText: "Password",
                  suffixIcon: IconButton(
                    icon: Icon(
                      hidePassword ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        hidePassword = !hidePassword;
                      });
                    },
                  ),
                ),
              ),

              TextFormField(
                controller: salary,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Salary"),
              ),

              TextFormField(
                controller: location,
                decoration: const InputDecoration(labelText: "Location"),
              ),

              DropdownButtonFormField(
                value: selectedRole,
                items: ["Admin", "Supervisor", "Accountant", "Staff"]
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => selectedRole = v!),
                decoration: const InputDecoration(labelText: "Role"),
              ),

              const SizedBox(height: 10),

              Text(
                "Joining Date: ${joiningDate!.day}/${joiningDate!.month}/${joiningDate!.year}",
              ),
              ElevatedButton(
                onPressed: () async {
                  DateTime? picked = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                    initialDate: joiningDate ?? DateTime.now(),
                  );
                  if (picked != null) setState(() => joiningDate = picked);
                },
                child: const Text("Pick Date"),
              ),

              const SizedBox(height: 10),

              ElevatedButton(
                onPressed: () => pickFile(true),
                child: Text(
                  photoPath == null ? "Upload Photo" : "Change Photo",
                ),
              ),

              ElevatedButton(
                onPressed: () => pickFile(false),
                child: Text(
                  aadharPath == null ? "Upload Aadhar" : "Change Aadhar",
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;

            widget.onSubmit({
              "name": name.text,
              "username": username.text, // updated field
              "phone": phone.text,
              "password": password.text,
              "role": selectedRole,
              "salary": double.tryParse(salary.text) ?? 0.0,
              "location": location.text,
              "joiningDate": joiningDate!,
              "photoPath": photoPath ?? "",
              "aadharPath": aadharPath ?? "",
            });
          },
          child: const Text("Save"),
        ),
      ],
    );
  }
}
