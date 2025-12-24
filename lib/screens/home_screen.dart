import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/budget_provider.dart';
import '../widgets/transaction_list.dart';
import '../widgets/chart_widget.dart';
import '../widgets/budget_progress_card.dart';
import 'add_transaction_screen.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final txProvider = Provider.of<TransactionProvider>(context);
    final budgetProvider = Provider.of<BudgetProvider>(context);

    // Load budgets for current month/year
    budgetProvider.loadBudgets(DateTime.now().month, DateTime.now().year);

    return Scaffold(
      appBar: AppBar(
        title: Text("Finance Tracker"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header: Balance + Income/Expense
            Container(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    "Current Balance",
                    style: TextStyle(fontSize: 18, color: Colors.grey[700]),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "\$${txProvider.balance.toStringAsFixed(2)}",
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildIncomeExpenseCard(
                          "Income", txProvider.totalIncome, Colors.green),
                      _buildIncomeExpenseCard(
                          "Expense", txProvider.totalExpense, Colors.red),
                    ],
                  ),
                ],
              ),
            ),




          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () {
          Navigator.push(
              context, MaterialPageRoute(builder: (_) => AddTransactionScreen()));
        },
      ),
    );
  }

  Widget _buildIncomeExpenseCard(String title, double amount, Color color) {
    return Card(
      elevation: 3,
      child: Container(
        width: 140,
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Text(title, style: TextStyle(color: Colors.grey[700])),
            SizedBox(height: 8),
            Text(
              "\$${amount.toStringAsFixed(2)}",
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
