import 'package:flutter/material.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../domain/entities/daily_schedule_item.dart';
import 'schedule_task_card.dart';

class HourSlot extends StatelessWidget {
  final int hourOfDay;
  final List<DailyScheduleItem> tasksInHour;
  final Map<String, Task> taskMap;
  final VoidCallback onAddTask;
  final Function(DailyScheduleItem) onRemoveTask;
  final Function(String, bool) onCompleteTask;
  final bool hasConflict;
  final bool isCurrentHour;
  final double? currentMinuteFraction; // 0.0 - 1.0 for red line position

  const HourSlot({
    super.key,
    required this.hourOfDay,
    required this.tasksInHour,
    required this.taskMap,
    required this.onAddTask,
    required this.onRemoveTask,
    required this.onCompleteTask,
    this.hasConflict = false,
    this.isCurrentHour = false,
    this.currentMinuteFraction,
  });

  String _formatHourLabel(int hour) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final h = hour % 12 == 0 ? 12 : hour % 12;
    return '${h.toString().padLeft(2, '0')}:00 $period';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Stack(
      children: [
        Container(
          constraints: const BoxConstraints(minHeight: 72),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: theme.dividerColor.withValues(alpha: 0.15),
                width: 1,
              ),
              left: BorderSide(
                color: hasConflict ? Colors.orange : Colors.transparent,
                width: hasConflict ? 4 : 0,
              ),
            ),
            color: hasConflict
                ? Colors.orange.withValues(alpha: 0.08)
                : (isCurrentHour
                      ? theme.primaryColor.withValues(alpha: 0.03)
                      : null),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left Time Label Column (Google Calendar style)
              Container(
                width: 70,
                padding: const EdgeInsets.only(top: 8, right: 8),
                alignment: Alignment.topRight,
                child: Text(
                  _formatHourLabel(hourOfDay),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isCurrentHour
                        ? FontWeight.bold
                        : FontWeight.w500,
                    color: isCurrentHour
                        ? Colors.red
                        : theme.textTheme.bodySmall?.color?.withValues(
                            alpha: 0.7,
                          ),
                  ),
                ),
              ),
              // Vertical Divider Line
              Container(
                width: 1,
                color: theme.dividerColor.withValues(alpha: 0.15),
              ),
              // Content Area (Tasks / Add slot)
              Expanded(
                child: InkWell(
                  onTap: tasksInHour.isEmpty
                      ? onAddTask
                      : () {
                          // Tap on occupied slot triggers conflict notice or shows info
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                children: const [
                                  Icon(Icons.info_outline, color: Colors.white),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'This time slot is already scheduled.',
                                    ),
                                  ),
                                ],
                              ),
                              backgroundColor: Colors.indigo,
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (hasConflict)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4, top: 4),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.orange.withValues(alpha: 0.9),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.warning_amber_rounded,
                                    size: 12,
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Schedule Conflict',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        if (tasksInHour.isEmpty)
                          Container(
                            height: 60,
                            alignment: Alignment.centerLeft,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.add_circle_outline,
                                  size: 16,
                                  color: theme.primaryColor.withValues(
                                    alpha: 0.4,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Add schedule...',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: theme.hintColor.withValues(
                                      alpha: 0.6,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          Column(
                            children: tasksInHour.map((scheduleItem) {
                              final task = taskMap[scheduleItem.taskId];
                              if (task == null) return const SizedBox();

                              return ScheduleTaskCard(
                                scheduleItem: scheduleItem,
                                task: task,
                                onTap: () {},
                                onDelete: () => onRemoveTask(scheduleItem),
                                onCompleted: (completed) {
                                  onCompleteTask(scheduleItem.id, completed);
                                },
                              );
                            }).toList(),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        // Google Calendar Current Time Red Line Indicator
        if (isCurrentHour && currentMinuteFraction != null)
          Positioned(
            top: 72 * currentMinuteFraction!,
            left: 60,
            right: 0,
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
                Expanded(child: Container(height: 2, color: Colors.red)),
              ],
            ),
          ),
      ],
    );
  }
}
