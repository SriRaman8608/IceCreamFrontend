import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../models/product_model.dart';
import '../services/product_service.dart';

class EditProductPopup extends StatefulWidget {
  final ProductModel product;

  const EditProductPopup({super.key, required this.product});

  @override
  State<EditProductPopup> createState() => _EditProductPopupState();
}

class _EditProductPopupState extends State<EditProductPopup> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _name;
  late TextEditingController _category;
  late TextEditingController _price;
  late TextEditingController _stock;
  late TextEditingController _description;

  String? _imagePath;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.product.name);
    _category = TextEditingController(text: widget.product.category);
    _price = TextEditingController(text: widget.product.price.toString());
    _stock = TextEditingController(text: widget.product.stock.toString());
    _description = TextEditingController(text: widget.product.description);
    _imagePath = widget.product.imageUrl;
  }

  Future<void> _pickImage() async {
    final XFile? f =
        await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (f != null) setState(() => _imagePath = f.path);
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    widget.product.name = _name.text.trim();
    widget.product.category = _category.text.trim();
    widget.product.price =
        double.tryParse(_price.text.trim()) ?? widget.product.price;
    widget.product.stock =
        int.tryParse(_stock.text.trim()) ?? widget.product.stock;
    widget.product.description = _description.text.trim();
    widget.product.imageUrl = _imagePath;

    await ProductService.updateProduct(widget.product);

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Product'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: "Name"),
                  validator: (v) => v!.isEmpty ? "Required" : null),
              TextFormField(
                  controller: _category,
                  decoration: const InputDecoration(labelText: "Category")),
              TextFormField(
                  controller: _price,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Price")),
              TextFormField(
                  controller: _stock,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Stock")),
              TextFormField(
                  controller: _description,
                  decoration: const InputDecoration(labelText: "Description")),
              const SizedBox(height: 12),
              Row(
                children: [
                  ElevatedButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.image),
                      label: const Text("Pick Image")),
                  const SizedBox(width: 10),
                  if (_imagePath != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(_imagePath!),
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                      ),
                    )
                ],
              )
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
        ElevatedButton(onPressed: _submit, child: const Text("Save")),
      ],
    );
  }
}
