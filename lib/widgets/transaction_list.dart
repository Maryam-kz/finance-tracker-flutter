import 'package:flutter/material.dart';
import '../models/transaction.dart';
import 'package:intl/intl.dart';

class TransactionList extends StatelessWidget {
  final List<Transaction> transactions;
  final Function(int)? onDelete;

  TransactionList({required this.transactions, this.onDelete});

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return Center(child: Text("No transactions yet."));
    }
    return ListView.builder(
      itemCount: transactions.length,
      itemBuilder: (ctx, index) {
        final tx = transactions[index];
        return Card(
          margin: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
          child: ListTile(
            leading: CircleAvatar(
              radius: 30,
              child: Padding(
                padding: const EdgeInsets.all(6.0),
                child: FittedBox(child: Text('\$${tx.amount}')),
              ),
            ),
            title: Text(tx.title, style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${tx.categoryId} • ${DateFormat.yMMMd().format(tx.date)}'),
            trailing: IconButton(
              icon: Icon(Icons.delete, color: Colors.red),
              onPressed: () {
                if (onDelete != null) onDelete!(tx.id!);
              },
            ),
          ),
        );
      },
    );
  }
}
