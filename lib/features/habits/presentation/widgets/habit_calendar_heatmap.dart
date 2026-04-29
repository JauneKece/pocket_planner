import 'package:flutter/material.dart';
import '../../domain/entities/habit_log.dart';

class HabitCalendarHeatmap extends StatelessWidget {
  final String habitId;
  final List<HabitLog> logs;
  final int weeksToShow;

  const HabitCalendarHeatmap({
    Key? key,
    required this.habitId,
    required this.logs,
    this.weeksToShow = 12,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Create a map of dates to completion status
    final logMap = <String, bool>{};
    for (final log in logs) {
      logMap[log.logDate] = log.completed;
    }

    // Generate weeks starting from 12 weeks ago
    final now = DateTime.now();
    final startDate = now.subtract(Duration(days: weeksToShow * 7));

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with day labels
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                SizedBox(
                  width: 30,
                  child: Text(
                    'Mo',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                  ),
                ),
                for (int i = 1; i < 7; i++)
                  SizedBox(
                    width: 30,
                    child: Text(
                      ['Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'][i - 1],
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                    ),
                  ),
              ],
            ),
          ),
          // Grid of habit squares
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (int i = 0; i < weeksToShow * 7; i++)
                  _buildHeatmapSquare(startDate.add(Duration(days: i)), logMap),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeatmapSquare(DateTime date, Map<String, bool> logMap) {
    final dateStr =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final isCompleted = logMap[dateStr] ?? false;
    final isFuture = date.isAfter(DateTime.now());

    Color getColor() {
      if (isFuture) return Colors.grey[200]!;
      if (isCompleted) return Colors.green;
      return Colors.grey[300]!;
    }

    return Tooltip(
      message: '$dateStr - ${isCompleted ? 'Completed' : 'Not completed'}',
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: getColor(),
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }
}
