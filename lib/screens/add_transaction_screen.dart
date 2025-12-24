import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/transaction.dart';
import '../providers/transaction_provider.dart';
import '../providers/category_provider.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({Key? key}) : super(key: key);

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();

  String _title = '';
  double _amount = 0;
  String _type = 'expense';
  int? _selectedCategoryId; // ⚡ Use int instead of Category object
  DateTime _selectedDate = DateTime.now();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Load categories for the initial type
    Provider.of<CategoryProvider>(context, listen: false).loadCategories(_type);
  }

  @override
  Widget build(BuildContext context) {
    final categoryProvider = Provider.of<CategoryProvider>(context);
    final transactionProvider = Provider.of<TransactionProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Transaction"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Title
              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Title",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                value == null || value.isEmpty ? "Enter title" : null,
                onSaved: (value) => _title = value!,
              ),
              const SizedBox(height: 16),

              // Amount
              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Amount",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) return "Enter amount";
                  if (double.tryParse(value) == null) return "Invalid number";
                  return null;
                },
                onSaved: (value) => _amount = double.parse(value!),
              ),
              const SizedBox(height: 16),

              // Type (Income / Expense)
              DropdownButtonFormField<String>(
                value: _type,
                decoration: const InputDecoration(
                  labelText: "Transaction Type",
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'expense', child: Text("Expense")),
                  DropdownMenuItem(value: 'income', child: Text("Income")),
                ],
                onChanged: (value) {
                  setState(() {
                    _type = value!;
                    _selectedCategoryId = null; // reset category
                    categoryProvider.loadCategories(_type);
                  });
                },
              ),
              const SizedBox(height: 16),

              // Category Selection
              DropdownButtonFormField<int>(
                value: _selectedCategoryId,
                decoration: const InputDecoration(
                  labelText: "Category",
                  border: OutlineInputBorder(),
                ),
                items: categoryProvider.categories.map((cat) {
                  return DropdownMenuItem<int>(
                    value: cat.id,
                    child: Row(
                      children: [
                        Icon(IconData(cat.iconCode, fontFamily: 'MaterialIcons')),
                        const SizedBox(width: 10),
                        Text(cat.name),
                      ],
                    ),
                  );
                }).toList(),
                validator: (value) =>
                value == null ? "Select category" : null,
                onChanged: (value) {
                  setState(() {
                    _selectedCategoryId = value;
                  });
                },
              ),
              const SizedBox(height: 16),

              // Date Picker
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  "Date: ${_selectedDate.toLocal().toString().split(' ')[0]}",
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: _pickDate,
              ),
              const SizedBox(height: 24),

              // Save Button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text(
                  "Save Transaction",
                  style: TextStyle(fontSize: 16),
                ),
                onPressed: () => _saveTransaction(transactionProvider),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // DATE PICKER
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  // SAVE TRANSACTION
  void _saveTransaction(TransactionProvider provider) {
    if (!_formKey.currentState!.validate()) return;

    _formKey.currentState!.save();

    final newTransaction = Transaction(
      title: _title,
      amount: _amount,
      type: _type,
      categoryId: _selectedCategoryId!, // use int
      date: _selectedDate,
    );

    provider.addTransaction(newTransaction);

    Navigator.pop(context);
  }
}
