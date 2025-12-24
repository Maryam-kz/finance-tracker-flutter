import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/budget.dart';
import 'transaction_provider.dart';

class BudgetProvider with ChangeNotifier {
  List<Budget> _budgets = [];
  List<Budget> get budgets => _budgets;

  final TransactionProvider txProvider;

  BudgetProvider({required this.txProvider});

  Future<void> loadBudgets(int month, int year) async {
    final db = DatabaseHelper();
    final budgetMaps = await db.getBudgets(month, year);

    // For each budget, calculate spent amount
    List<Budget> loadedBudgets = [];
    for (var map in budgetMaps) {
      final categoryId = map['category_id'];
      double spent = txProvider.transactions
          .where((tx) =>
      tx.type == 'expense' &&
          tx.date.month == month &&
          tx.date.year == year &&
          tx.categoryId == categoryId)
          .fold(0, (sum, tx) => sum + tx.amount);

      // Get category name (from provider or mock)
      String categoryName = txProvider.getCategoryNameById(categoryId);

      loadedBudgets.add(Budget.fromMap(map, categoryName, spent));
    }

    _budgets = loadedBudgets;
    notifyListeners();
  }

  Future<void> addBudget(Budget budget, int month, int year) async {
    final db = DatabaseHelper();
    await db.insertBudget(budget);
    await loadBudgets(month, year);
  }

  Future<void> updateBudget(Budget budget, int month, int year) async {
    final db = DatabaseHelper();
    await db.updateBudget(budget);
    await loadBudgets(month, year);
  }

  Future<void> deleteBudget(int id, int month, int year) async {
    final db = DatabaseHelper();
    await db.deleteBudget(id);
    await loadBudgets(month, year);
  }
}
