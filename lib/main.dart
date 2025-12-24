import 'package:finance_tracker/providers/category_provider.dart';
import 'package:finance_tracker/screens/bottom_nav_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/transaction_provider.dart';
import 'providers/budget_provider.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TransactionProvider()),
        ChangeNotifierProxyProvider<TransactionProvider, BudgetProvider>(
          create: (ctx) => BudgetProvider(txProvider: ctx.read<TransactionProvider>()),
          update: (ctx, txProvider, previous) => BudgetProvider(txProvider: txProvider),
        ),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),

      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Finance Tracker',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          brightness: Brightness.light,
        ),
        darkTheme: ThemeData(
          brightness: Brightness.dark,
          primarySwatch: Colors.blue,
        ),
        home: BottomNavScreen(),
      ),
    );
  }
}
