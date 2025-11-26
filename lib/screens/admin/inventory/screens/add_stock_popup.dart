import 'package:flutter/material.dart';
import '../../../../models/product_model.dart';
import '../services/stock_service.dart';

class AddStockPopup extends StatefulWidget {
  final ProductModel product;
  const AddStockPopup({super.key, required this.product});

  @override
  State<AddStockPopup> createState() => _AddStockPopupState();
}

class _AddStockPopupState extends State<AddStockPopup> {
  final _qtyCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  void _submit() async {
    final qty = int.tryParse(_qtyCtrl.text.trim()) ?? 0;

    if (qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter a positive quantity")),
      );
      return;
    }

    // Add stock via service (no Hive.openBox here)
    await StockService.addStock(
      widget.product.id,
      qty,
      note: _noteCtrl.text.trim(),
    );

    Navigator.pop(context, true); // Close popup and refresh parent
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text("Add stock for ${widget.product.name}"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _qtyCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: "Quantity"),
          ),
          TextField(
            controller: _noteCtrl,
            decoration: const InputDecoration(labelText: "Note (optional)"),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: const Text("Add"),
        ),
      ],
    );
  }
}
