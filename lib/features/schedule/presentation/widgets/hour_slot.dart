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

  const HourSlot({
    Key? key,
    required this.hourOfDay,
    required this.tasksInHour,
    required this.taskMap,
    required this.onAddTask,
    required this.onRemoveTask,
    required this.onCompleteTask,
    this.hasConflict = false,
  }) : super(key: key);

  String _formatHour(int hour) {
    return '${hour.toString().padLeft(2, '0')}:00 - ${(hour + 1).toString().padLeft(2, '0')}:00';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey[300]!, width: 1),
          left: BorderSide(
            color: hasConflict ? Colors.orange : Colors.transparent,
            width: hasConflict ? 4 : 0,
          ),
        ),
        color: hasConflict ? Colors.orange[50] : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hour header
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Time
                SizedBox(
                  width: 120,
                  child: Text(
                    _formatHour(hourOfDay),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey,
                    ),
                  ),
                ),
                // Conflict warning if any
                if (hasConflict) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.warning, size: 12, color: Colors.white),
                        SizedBox(width: 4),
                        Text(
                          'Conflict',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Tasks list
          if (tasksInHour.isEmpty)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'No tasks scheduled',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[500],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: onAddTask,
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Add'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                children: [
                  ...tasksInHour.map((scheduleItem) {
                    final task = taskMap[scheduleItem.taskId];
                    if (task == null) return const SizedBox();

                    return ScheduleTaskCard(
                      scheduleItem: scheduleItem,
                      task: task,
                      onTap: () {
                        // TODO: Navigate to task detail
                      },
                      onDelete: () {
                        onRemoveTask(scheduleItem);
                      },
                      onCompleted: (completed) {
                        onCompleteTask(scheduleItem.id, completed);
                      },
                    );
                  }).toList(),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: onAddTask,
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Add Another Task'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
