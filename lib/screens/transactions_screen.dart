import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../models/transaction_filter.dart';
import '../widgets/transaction_list.dart';

class TransactionsScreen extends StatefulWidget {
  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  TransactionFilter filter = TransactionFilter();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // Load transactions when screen initializes
    Future.microtask(() async {
      await Provider.of<TransactionProvider>(context, listen: false).loadTransactions();
      setState(() {
        _isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Transactions"),
        actions: [
          IconButton(
            icon: Icon(Icons.filter_list),
            onPressed: () => _openFilterSheet(context),
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search transactions...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  filter.searchQuery = value;
                });
              },
            ),
          ),
          // Transaction list
          Expanded(
            child: Consumer<TransactionProvider>(
              builder: (context, txProvider, child) {
                final transactions = txProvider.getFilteredTransactions(filter);

                if (transactions.isEmpty) {
                  return Center(child: Text("No transactions found."));
                }

                return TransactionList(
                  transactions: transactions,
                  onDelete: (id) => txProvider.deleteTransaction(id),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _openFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("Filters",
                      style:
                      TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

                  // Type filter
                  DropdownButton<String?>(
                    value: filter.type,
                    hint: Text("Transaction Type"),
                    isExpanded: true,
                    items: [
                      DropdownMenuItem(value: null, child: Text("All")),
                      DropdownMenuItem(value: 'income', child: Text("Income")),
                      DropdownMenuItem(value: 'expense', child: Text("Expense")),
                    ],
                    onChanged: (value) {
                      setModalState(() => filter.type = value);
                    },
                  ),

                  // Sort options
                  SwitchListTile(
                    title: Text("Sort by Amount"),
                    value: filter.sortByAmount,
                    onChanged: (value) {
                      setModalState(() => filter.sortByAmount = value);
                    },
                  ),

                  SwitchListTile(
                    title: Text("Ascending Order"),
                    value: filter.ascending,
                    onChanged: (value) {
                      setModalState(() => filter.ascending = value);
                    },
                  ),

                  SizedBox(height: 10),

                  ElevatedButton(
                    child: Text("Apply Filters"),
                    onPressed: () {
                      setState(() {}); // refresh list with new filter
                      Navigator.pop(context);
                    },
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }
}
