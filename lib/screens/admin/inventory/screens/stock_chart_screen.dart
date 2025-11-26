import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../models/product_model.dart';
import '../../../../models/stock_history_model.dart';

class StockChartScreen extends StatelessWidget {
  final ProductModel product;
  const StockChartScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final Box<StockHistoryModel> hb = Hive.box<StockHistoryModel>('stock_history');
    final entries = hb.values.where((h) => h.productId == product.id).toList()..sort((a,b)=>a.timestamp.compareTo(b.timestamp));
    if (entries.isEmpty) {
      return Scaffold(appBar: AppBar(title: Text('${product.name} Chart')), body: const Center(child: Text('No history')));
    }

    // cumulative over entries
    double cum = 0;
    final spots = <FlSpot>[];
    for (var i = 0; i < entries.length; i++) {
      cum += entries[i].change;
      spots.add(FlSpot(i.toDouble(), cum));
    }

    return Scaffold(
      appBar: AppBar(title: Text('${product.name} Chart')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: LineChart(LineChartData(
          gridData: FlGridData(show: true),
          borderData: FlBorderData(show: true),
          titlesData: FlTitlesData(show: false),
          lineBarsData: [LineChartBarData(spots: spots, isCurved: true, barWidth: 3)],
        )),
      ),
    );
  }
}
