import 'package:flutter/material.dart';
import '../widgets/chart_widget.dart';

class ChartsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Analytics & Charts"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: ChartWidget(), // All charts: Pie + Line
        ),
      ),
    );
  }
}
