import 'package:flutter/material.dart';

class SalaryMonthSelector extends StatefulWidget {
  const SalaryMonthSelector({super.key});

  @override
  State<SalaryMonthSelector> createState() => _SalaryMonthSelectorState();
}

class _SalaryMonthSelectorState extends State<SalaryMonthSelector> {
  int _selected = 1;
  final TextEditingController _customCtrl = TextEditingController();

  void _choose(int m) => setState(() {
        _selected = m;
        _customCtrl.clear();
      });

  void _submit() {
    int months = _selected;
    if (_customCtrl.text.isNotEmpty) {
      final parsed = int.tryParse(_customCtrl.text);
      if (parsed != null && parsed > 0) months = parsed;
    }
    Navigator.pop(context, months);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Select months to pay"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(label: const Text("1 month"), selected: _selected == 1, onSelected: (_) => _choose(1)),
              ChoiceChip(label: const Text("2 months"), selected: _selected == 2, onSelected: (_) => _choose(2)),
              ChoiceChip(label: const Text("3 months"), selected: _selected == 3, onSelected: (_) => _choose(3)),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _customCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: "Custom months (e.g. 6)"),
            onChanged: (_) => setState(() => _selected = -1),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
        ElevatedButton(onPressed: _submit, child: const Text("Proceed")),
      ],
    );
  }
}
