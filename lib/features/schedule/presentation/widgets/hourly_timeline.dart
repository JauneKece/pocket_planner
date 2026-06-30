import 'package:flutter/material.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../domain/entities/daily_schedule_item.dart';
import 'hour_slot.dart';

class HourlyTimeline extends StatelessWidget {
  final List<DailyScheduleItem> scheduleItems;
  final Map<String, Task> taskMap;
  final Map<int, bool> conflictHours; // hour -> hasConflict
  final VoidCallback Function(int hour) onAddTask;
  final Function(DailyScheduleItem) onRemoveTask;
  final Function(String, bool) onCompleteTask;

  const HourlyTimeline({
    Key? key,
    required this.scheduleItems,
    required this.taskMap,
    required this.conflictHours,
    required this.onAddTask,
    required this.onRemoveTask,
    required this.onCompleteTask,
  }) : super(key: key);

  List<DailyScheduleItem> _getTasksForHour(int hour) {
    return scheduleItems.where((item) {
      final startTime = item.startTime; // Always String in "HH:mm" format
      final parts = startTime.split(':');
      if (parts.isNotEmpty) {
        final parsedHour = int.tryParse(parts.first);
        return parsedHour == hour;
      }
      return false;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 24,
      itemBuilder: (context, index) {
        final hour = index;
        final tasksInHour = _getTasksForHour(hour);
        final hasConflict = conflictHours[hour] ?? false;

        return HourSlot(
          hourOfDay: hour,
          tasksInHour: tasksInHour,
          taskMap: taskMap,
          onAddTask: onAddTask(hour),
          onRemoveTask: onRemoveTask,
          onCompleteTask: onCompleteTask,
          hasConflict: hasConflict,
        );
      },
    );
  }
}
