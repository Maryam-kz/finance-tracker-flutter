import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';

class ChartWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TransactionProvider>(context);

    double totalIncome = provider.totalIncome;
    double totalExpense = provider.totalExpense;

    // Pie Chart Sections
    final pieSections = [
      PieChartSectionData(
        value: totalIncome,
        title: 'Income',
        color: Colors.green,
        radius: 60,
        titleStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
      ),
      PieChartSectionData(
        value: totalExpense,
        title: 'Expense',
        color: Colors.red,
        radius: 60,
        titleStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
      ),
    ];

    // Line Chart Data – Balance trend over last 7 days
    List<FlSpot> spots = [];
    final last7Days = provider.getBalanceTrend(7); // Returns Map<DateTime,double>

    int i = 0;
    last7Days.forEach((date, balance) {
      spots.add(FlSpot(i.toDouble(), balance));
      i++;
    });

    return Column(
      children: [
        SizedBox(height: 16),
        Text("Income vs Expense", style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(
          height: 200,
          child: PieChart(PieChartData(sections: pieSections, sectionsSpace: 2, centerSpaceRadius: 0)),
        ),
        SizedBox(height: 16),
        Text("Balance Trend (Last 7 Days)", style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(
          height: 200,
          child: LineChart(LineChartData(
            gridData: FlGridData(show: true),
            titlesData: FlTitlesData(
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: true, getTitlesWidget: (value, meta) {
                  int index = value.toInt();
                  if (index < last7Days.length) {
                    DateTime date = last7Days.keys.elementAt(index);
                    return Text("${date.day}/${date.month}");
                  }
                  return Text("");
                }),
              ),
            ),
            borderData: FlBorderData(show: true),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                color: Colors.blue,
                barWidth: 3,
                dotData: FlDotData(show: true),
              )
            ],
          )),
        )
      ],
    );
  }
}
