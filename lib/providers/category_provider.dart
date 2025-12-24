import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/category.dart';

class CategoryProvider with ChangeNotifier {
  List<Category> _categories = [];

  List<Category> get categories => _categories;

  Future<void> loadCategories(String type) async {
    _categories = await DatabaseHelper().getCategories(type);
    notifyListeners();
  }
  Future<void> addCategory(Category category) async {
    final db = DatabaseHelper();
    await db.insertCategory(category);      // insert into DB
    await loadCategories(category.type);    // reload list
  }


  Future<void> deleteCategory(int id, String type) async {
    await DatabaseHelper().deleteCategory(id);
    await loadCategories(type);
  }
  String getCategoryNameById(int? id) {
    if (id == null) return "Unknown";
    final cat = _categories.firstWhere(
          (c) => c.id == id,
      orElse: () => Category(id: 0, name: "Unknown", type: "", iconCode: 0),
    );
    return cat.name;
  }

}
