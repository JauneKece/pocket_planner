import 'package:flutter/material.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../domain/entities/daily_schedule_item.dart';
import 'hour_slot.dart';
import 'schedule_task_card.dart';

class HourlyTimeline extends StatelessWidget {
  final List<DailyScheduleItem> scheduleItems;
  final Map<String, Task> taskMap;
  final Map<int, bool> conflictHours; // hour -> hasConflict
  final VoidCallback Function(int hour) onAddTask;
  final Function(DailyScheduleItem) onRemoveTask;
  final Function(String, bool) onCompleteTask;
  final DateTime selectedDate;

  const HourlyTimeline({
    super.key,
    required this.scheduleItems,
    required this.taskMap,
    required this.conflictHours,
    required this.onAddTask,
    required this.onRemoveTask,
    required this.onCompleteTask,
    required this.selectedDate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final isToday =
        now.year == selectedDate.year &&
        now.month == selectedDate.month &&
        now.day == selectedDate.day;

    const double slotHeight = 72.0;

    return SingleChildScrollView(
      child: Stack(
        children: [
          // Background 24H Hour Slots (Grid lines & time labels)
          Column(
            children: List.generate(24, (hour) {
              final isCurrentHour = isToday && now.hour == hour;
              final currentMinuteFraction = isCurrentHour
                  ? (now.minute / 60.0)
                  : null;

              return HourSlot(
                hourOfDay: hour,
                tasksInHour: const [],
                taskMap: taskMap,
                onAddTask: onAddTask(hour),
                onRemoveTask: onRemoveTask,
                onCompleteTask: onCompleteTask,
                hasConflict: conflictHours[hour] ?? false,
                isCurrentHour: isCurrentHour,
                currentMinuteFraction: currentMinuteFraction,
              );
            }),
          ),

          // Schedule Event Cards overlay (Single card per schedule item scaled to duration)
          ...scheduleItems.map((item) {
            final task = taskMap[item.taskId];
            if (task == null) return const SizedBox();

            final startParts = item.startTime.split(':');
            final endParts = item.endTime.split(':');
            if (startParts.isEmpty || endParts.isEmpty) return const SizedBox();

            final startHour = int.tryParse(startParts[0]) ?? 0;
            final startMin = startParts.length > 1
                ? (int.tryParse(startParts[1]) ?? 0)
                : 0;
            final endHour = int.tryParse(endParts[0]) ?? (startHour + 1);
            final endMin = endParts.length > 1
                ? (int.tryParse(endParts[1]) ?? 0)
                : 0;

            final startTotalMinutes = startHour * 60 + startMin;
            final endTotalMinutes = endHour * 60 + endMin;
            final durationMinutes = (endTotalMinutes - startTotalMinutes).clamp(
              15,
              24 * 60,
            );

            final topOffset = (startTotalMinutes / 60.0) * slotHeight;
            final cardHeight = (durationMinutes / 60.0) * slotHeight;

            return Positioned(
              top: topOffset,
              left: 71,
              right: 8,
              height: cardHeight - 2,
              child: ScheduleTaskCard(
                scheduleItem: item,
                task: task,
                onTap: () {},
                onDelete: () => onRemoveTask(item),
                onCompleted: (completed) {
                  onCompleteTask(item.id, completed);
                },
              ),
            );
          }),
        ],
      ),
    );
  }
}
