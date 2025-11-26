import 'package:flutter/material.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String searchQuery = "";
  String selectedTypeFilter = "All";
  DateTime? selectedDate;

  final List<Map<String, dynamic>> transactions = [
    // Sample data: replace with Hive / API
    {
      "id": "TXN1001",
      "title": "Order #001",
      "customer": "Ravi Kumar",
      "amount": 850,
      "mode": "Cash",
      "date": DateTime.now().subtract(const Duration(days: 8)),
      "items": "2 Ice Creams, 1 Cone",
    },
    {
      "id": "TXN1002",
      "title": "Order #002",
      "customer": "Priya Sharma",
      "amount": 300,
      "mode": "UPI",
      "date": DateTime.now().subtract(const Duration(days: 3)),
      "items": "1 Sundae",
    },
    {
      "id": "TXN1003",
      "title": "Order #003",
      "customer": "Amit",
      "amount": 450,
      "mode": "Card",
      "date": DateTime.now().subtract(const Duration(days: 1)),
      "items": "Family Pack Strawberry",
    },
  ];

  final List<String> typeFilters = ["All", "Cash", "UPI", "Card", "Refund"];

  List<Map<String, dynamic>> get filteredTransactions {
    return transactions.where((tx) {
      final matchesSearch = searchQuery.isEmpty ||
          tx['title'].toString().toLowerCase().contains(searchQuery.toLowerCase()) ||
          tx['customer'].toString().toLowerCase().contains(searchQuery.toLowerCase()) ||
          tx['items'].toString().toLowerCase().contains(searchQuery.toLowerCase()) ||
          tx['id'].toString().toLowerCase().contains(searchQuery.toLowerCase());

      final matchesType =
          selectedTypeFilter == "All" || tx['mode'].toString() == selectedTypeFilter;

      final matchesDate = selectedDate == null ||
          (tx['date'] as DateTime).year == selectedDate!.year &&
              (tx['date'] as DateTime).month == selectedDate!.month &&
              (tx['date'] as DateTime).day == selectedDate!.day;

      return matchesSearch && matchesType && matchesDate;
    }).toList()
      ..sort((a, b) => (b['date'] as DateTime).compareTo(a['date'] as DateTime));
  }

  void _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  void _showDetailsPopup(Map<String, dynamic> tx) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(tx['title'] ?? "Details"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Payment ID: ${tx['id'] ?? '-'}"),
            const SizedBox(height: 6),
            Text("Customer: ${tx['customer'] ?? '-'}"),
            const SizedBox(height: 6),
            Text("Amount: ₹${tx['amount'] ?? 0}"),
            const SizedBox(height: 6),
            Text("Mode: ${tx['mode'] ?? '-'}"),
            const SizedBox(height: 6),
            Text("Date: ${_formatDate(tx['date'] as DateTime)}"),
            const SizedBox(height: 12),
            const Text("Items:", style: TextStyle(fontWeight: FontWeight.bold)),
            Text(tx['items'] ?? '-'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Close")),
        ],
      ),
    );
  }

  String _formatDate(DateTime d) => "${d.day.toString().padLeft(2,'0')}/${d.month.toString().padLeft(2,'0')}/${d.year}";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Transactions"), backgroundColor: Colors.pinkAccent),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: "Search by order id, customer, items...",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(() => searchQuery = ""),
                      )
                    : null,
              ),
              onChanged: (v) => setState(() => searchQuery = v),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: typeFilters.map((type) {
                        final selected = selectedTypeFilter == type;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(type),
                            selected: selected,
                            selectedColor: Colors.pinkAccent,
                            backgroundColor: Colors.grey.shade200,
                            labelStyle: TextStyle(color: selected ? Colors.white : Colors.black),
                            onSelected: (_) => setState(() => selectedTypeFilter = type),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(icon: const Icon(Icons.date_range, color: Colors.pinkAccent), onPressed: _pickDate),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                Text("${filteredTransactions.length} results", style: const TextStyle(fontWeight: FontWeight.bold)),
                const Spacer(),
                if (searchQuery.isNotEmpty || selectedTypeFilter != "All" || selectedDate != null)
                  TextButton(
                    onPressed: () => setState(() {
                      searchQuery = "";
                      selectedTypeFilter = "All";
                      selectedDate = null;
                    }),
                    child: const Text("Clear filters"),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: ListView.separated(
              itemCount: filteredTransactions.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, index) {
                final tx = filteredTransactions[index];
                return ListTile(
                  leading: const Icon(Icons.receipt_long, color: Colors.pinkAccent),
                  title: Text(tx['title'] ?? ''),
                  subtitle: Text("${_formatDate(tx['date'] as DateTime)} • ${tx['items'] ?? ''}"),
                  trailing: Text("₹${tx['amount'] ?? 0}"),
                  onTap: () => _showDetailsPopup(tx),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
