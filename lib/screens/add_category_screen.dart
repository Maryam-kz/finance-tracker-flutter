import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../providers/category_provider.dart';

class AddCategoryScreen extends StatefulWidget {
  const AddCategoryScreen({Key? key}) : super(key: key);

  @override
  State<AddCategoryScreen> createState() => _AddCategoryScreenState();
}

class _AddCategoryScreenState extends State<AddCategoryScreen> {
  final _formKey = GlobalKey<FormState>();
  String _name = '';
  String _type = 'expense';
  IconData _selectedIcon = Icons.category;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Add Category"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Category Name
              TextFormField(
                decoration: InputDecoration(
                  labelText: "Category Name",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                value == null || value.isEmpty ? "Enter name" : null,
                onSaved: (value) => _name = value!,
              ),
              SizedBox(height: 16),

              // Transaction Type
              DropdownButtonFormField<String>(
                value: _type,
                decoration: InputDecoration(
                  labelText: "Type",
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'expense', child: Text("Expense")),
                  DropdownMenuItem(value: 'income', child: Text("Income")),
                ],
                onChanged: (value) {
                  setState(() {
                    _type = value!;
                  });
                },
              ),
              SizedBox(height: 16),

              // Icon selection (simple example)
              Row(
                children: [
                  Icon(_selectedIcon, size: 36),
                  SizedBox(width: 16),
                  ElevatedButton(
                    child: Text("Change Icon"),
                    onPressed: () {
                      // For simplicity, just toggle between two icons
                      setState(() {
                        _selectedIcon =
                        _selectedIcon == Icons.category ? Icons.star : Icons.category;
                      });
                    },
                  ),
                ],
              ),

              SizedBox(height: 24),

              // Save Button
              ElevatedButton(
                onPressed: _saveCategory,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    "Add Category",
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveCategory() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    final category = Category(
      name: _name,
      type: _type,
      iconCode: _selectedIcon.codePoint,
    );

    try {
      await Provider.of<CategoryProvider>(context, listen: false)
          .addCategory(category);

      // Success: close screen
      Navigator.pop(context);
    } catch (e) {
      // Show error to user
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to add category: $e")),
      );
    }
  }

}
