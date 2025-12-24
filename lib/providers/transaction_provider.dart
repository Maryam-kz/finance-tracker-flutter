import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/transaction.dart';
import '../models/transaction_filter.dart';

class TransactionProvider with ChangeNotifier {
  List<Transaction> _transactions = [];

  List<Transaction> get transactions => _transactions;

  Future<void> loadTransactions() async {
    _transactions = await DatabaseHelper().getTransactions();
    print("Loaded transactions: $_transactions");
    notifyListeners();
  }



  Future<void> addTransaction(Transaction tx) async {
    await DatabaseHelper().insertTransaction(tx);
    print("Transaction inserted: ${tx.title}, ${tx.amount}");
    await loadTransactions(); // now works because loadTransactions returns Future<void>
    print("Transactions after load: $_transactions");
  }


  void deleteTransaction(int id) async {
    await DatabaseHelper().deleteTransaction(id);
    loadTransactions();
  }

  double get totalIncome =>
      _transactions.where((tx) => tx.type == 'income').fold(0, (sum, tx) => sum + tx.amount);

  double get totalExpense =>
      _transactions.where((tx) => tx.type == 'expense').fold(0, (sum, tx) => sum + tx.amount);

  double get balance => totalIncome - totalExpense;
  Map<DateTime, double> getBalanceTrend(int days) {
    Map<DateTime, double> trend = {};
    DateTime today = DateTime.now();
    for (int i = days - 1; i >= 0; i--) {
      DateTime day = today.subtract(Duration(days: i));
      double income = _transactions
          .where((tx) => tx.type == 'income' && isSameDay(tx.date, day))
          .fold(0, (sum, tx) => sum + tx.amount);
      double expense = _transactions
          .where((tx) => tx.type == 'expense' && isSameDay(tx.date, day))
          .fold(0, (sum, tx) => sum + tx.amount);
      trend[day] = income - expense; // daily balance change
    }
    return trend;
  }

  bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  // Example helper to get category name by id
  String getCategoryNameById(int id) {
    // You can implement this based on your category provider or a local map
    return "Category $id"; // placeholder
  }

  List<Transaction> getFilteredTransactions(TransactionFilter filter) {
    List<Transaction> list = [..._transactions];

    // Search
    if (filter.searchQuery.isNotEmpty) {
      list = list
          .where((tx) =>
          tx.title.toLowerCase().contains(filter.searchQuery.toLowerCase()))
          .toList();
    }

    // Type filter
    if (filter.type != null) {
      list = list.where((tx) => tx.type == filter.type).toList();
    }

    // Category filter
    if (filter.categoryId != null) {
      list = list.where((tx) => tx.categoryId == filter.categoryId).toList();
    }

    // Date range
    if (filter.startDate != null && filter.endDate != null) {
      list = list.where((tx) =>
      tx.date.isAfter(filter.startDate!) &&
          tx.date.isBefore(filter.endDate!)).toList();
    }

    // Sorting
    list.sort((a, b) {
      int result;
      if (filter.sortByAmount) {
        result = a.amount.compareTo(b.amount);
      } else {
        result = a.date.compareTo(b.date);
      }
      return filter.ascending ? result : -result;
    });

    return list;
  }

}