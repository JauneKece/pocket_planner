import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class HabitCompletionPieChart extends StatelessWidget {
  final Map<String, double> habitCompletionRates;
  final int activeHabits;

  const HabitCompletionPieChart({
    required this.habitCompletionRates,
    required this.activeHabits,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (habitCompletionRates.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No habits tracked'),
        ),
      );
    }

    // Calculate average completion rate
    double totalRate = 0;
    for (final rate in habitCompletionRates.values) {
      totalRate += rate;
    }
    final averageRate = habitCompletionRates.isEmpty
        ? 0.0
        : totalRate / habitCompletionRates.length;

    return Container(
      height: 300,
      padding: const EdgeInsets.all(16),
      child: PieChart(
        PieChartData(
          sections: [
            PieChartSectionData(
              value: averageRate * 100,
              title: '${(averageRate * 100).toStringAsFixed(1)}%',
              color: Colors.green,
              radius: 80,
              titleStyle: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            PieChartSectionData(
              value: (1 - averageRate) * 100,
              title: '${((1 - averageRate) * 100).toStringAsFixed(1)}%',
              color: Colors.grey[300]!,
              radius: 80,
              titleStyle: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
          centerSpaceRadius: 40,
        ),
      ),
    );
  }
}
