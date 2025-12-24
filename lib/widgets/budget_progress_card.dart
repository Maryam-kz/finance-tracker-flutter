import 'package:flutter/material.dart';
import '../models/budget.dart';

class BudgetProgressCard extends StatelessWidget {
  final Budget budget;

  BudgetProgressCard({required this.budget});

  @override
  Widget build(BuildContext context) {
    double percentage = (budget.spent / budget.amount);
    if (percentage > 1) percentage = 1;

    return Container(
      width: 180,
      margin: EdgeInsets.only(left: 12),
      child: Card(
        elevation: 3,
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                budget.categoryName,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              SizedBox(height: 8),
              LinearProgressIndicator(
                value: percentage,
                color: percentage < 1 ? Colors.green : Colors.red,
                backgroundColor: Colors.grey[300],
              ),
              SizedBox(height: 8),
              Text(
                "\$${budget.spent.toStringAsFixed(2)} / \$${budget.amount.toStringAsFixed(2)}",
                style: TextStyle(fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
