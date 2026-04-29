import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../core/constants/app_colors.dart';

class ChartData {
  final String label;
  final double value;
  ChartData(this.label, this.value);
}

class PerformanceChart extends StatelessWidget {
  final List<ChartData> data;
  final String title;
  final ChartType type;

  const PerformanceChart({
    super.key,
    required this.data,
    required this.title,
    this.type = ChartType.bar,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: Text('No data available for chart')),
        ),
      );
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: SfCartesianChart(
                primaryXAxis: CategoryAxis(),
                title: const ChartTitle(text: ''),
                legend: const Legend(isVisible: false),
                series: _getSeries(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<CartesianSeries<ChartData, String>> _getSeries() {
    if (type == ChartType.bar) {
      return [
        ColumnSeries<ChartData, String>(
          dataSource: data,
          xValueMapper: (d, _) => d.label,
          yValueMapper: (d, _) => d.value,
          color: AppColors.primary,
          dataLabelSettings: const DataLabelSettings(isVisible: true),
        )
      ];
    } else {
      return [
        LineSeries<ChartData, String>(
          dataSource: data,
          xValueMapper: (d, _) => d.label,
          yValueMapper: (d, _) => d.value,
          color: AppColors.secondary,
          markerSettings: const MarkerSettings(isVisible: true),
          dataLabelSettings: const DataLabelSettings(isVisible: true),
        )
      ];
    }
  }
}

enum ChartType { bar, line }