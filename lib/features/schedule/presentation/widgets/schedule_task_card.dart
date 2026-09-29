import 'package:flutter/material.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../domain/entities/daily_schedule_item.dart';

class ScheduleTaskCard extends StatelessWidget {
  final DailyScheduleItem scheduleItem;
  final Task task;
  final VoidCallback onTap;
  final VoidCallback? onDelete;
  final ValueChanged<bool>? onCompleted;

  const ScheduleTaskCard({
    super.key,
    required this.scheduleItem,
    required this.task,
    required this.onTap,
    this.onDelete,
    this.onCompleted,
  });

  String _getPriorityLabel(int priority) {
    switch (priority) {
      case 1:
        return 'Low';
      case 2:
        return 'Medium';
      case 3:
        return 'High';
      default:
        return 'Normal';
    }
  }

  Color _getPriorityColor(int priority) {
    switch (priority) {
      case 1:
        return const Color(0xFF10B981); // Emerald Green
      case 2:
        return const Color(0xFFF59E0B); // Amber
      case 3:
        return const Color(0xFFEF4444); // Red
      default:
        return const Color(0xFF6366F1); // Indigo
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accentColor = _getPriorityColor(task.priority);
    final isDone = scheduleItem.completed;
    final durationMinutes = scheduleItem.getDurationMinutes();
    final durationStr = durationMinutes < 60
        ? '${durationMinutes}m'
        : '${durationMinutes ~/ 60}h ${durationMinutes % 60}m';

    final isDark = theme.brightness == Brightness.dark;
    final cardBgColor = isDone
        ? (isDark ? const Color(0xFF2D2D3A) : Colors.grey[200]!)
        : (isDark ? const Color(0xFF1E1E2E) : const Color(0xFFF3F4F6));
    final borderColor = isDone
        ? Colors.grey.withValues(alpha: 0.3)
        : accentColor.withValues(alpha: 0.5);

    return Container(
      margin: const EdgeInsets.only(top: 2, bottom: 2, right: 4),
      decoration: BoxDecoration(
        color: cardBgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Left Bar Accent (Solid Priority Color)
            Container(width: 5, color: isDone ? Colors.grey : accentColor),
            const SizedBox(width: 6),
            // Checkbox
            Center(
              child: SizedBox(
                width: 32,
                height: 32,
                child: Checkbox(
                  value: isDone,
                  activeColor: accentColor,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  onChanged: (value) {
                    onCompleted?.call(value ?? false);
                  },
                ),
              ),
            ),
            const SizedBox(width: 4),
            // Title & Time info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Task Title
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isDone
                            ? (isDark ? Colors.grey[500] : Colors.grey[600])
                            : (isDark ? Colors.white : Colors.black87),
                        decoration: isDone ? TextDecoration.lineThrough : null,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    // Time Range & Duration Badge Row
                    Row(
                      children: [
                        Icon(
                          Icons.access_time_filled_rounded,
                          size: 12,
                          color: isDone ? Colors.grey : accentColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${scheduleItem.startTime} - ${scheduleItem.endTime}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isDone
                                ? Colors.grey
                                : (isDark
                                      ? Colors.grey[300]
                                      : Colors.grey[700]),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            durationStr,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: accentColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // Popup Menu (3 dots)
            Center(
              child: SizedBox(
                width: 32,
                child: PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    Icons.more_vert,
                    size: 18,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                  onSelected: (value) {
                    if (value == 'delete' && onDelete != null) {
                      onDelete!();
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                            size: 18,
                          ),
                          SizedBox(width: 8),
                          Text('Delete', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
