import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/task.dart';
import '../bloc/task_bloc.dart';
import 'task_card.dart';

class SubTaskListWidget extends StatefulWidget {
  final String parentTaskId;
  final List<Task> subTasks;

  const SubTaskListWidget({
    Key? key,
    required this.parentTaskId,
    required this.subTasks,
  }) : super(key: key);

  @override
  State<SubTaskListWidget> createState() => _SubTaskListWidgetState();
}

class _SubTaskListWidgetState extends State<SubTaskListWidget> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasSubTasks = widget.subTasks.isNotEmpty;
    final completedCount = widget.subTasks
        .where((t) => t.status == 'done')
        .length;
    final progressPercent = hasSubTasks
        ? (completedCount / widget.subTasks.length)
        : 0.0;

    return Column(
      children: [
        if (hasSubTasks)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: GestureDetector(
              onTap: () {
                setState(() => _isExpanded = !_isExpanded);
              },
              child: Row(
                children: [
                  Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Subtasks ($completedCount/${widget.subTasks.length})',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  if (hasSubTasks)
                    SizedBox(
                      width: 50,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progressPercent,
                          minHeight: 4,
                          backgroundColor:
                              theme.colorScheme.surfaceContainerHighest,
                          valueColor: AlwaysStoppedAnimation(
                            theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        if (_isExpanded && hasSubTasks)
          Padding(
            padding: const EdgeInsets.only(left: 24, right: 16, bottom: 16),
            child: Column(
              children: [
                ...widget.subTasks.map(
                  (subTask) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _buildSubTaskItem(context, subTask),
                  ),
                ),
                // Add sub-task button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _showAddSubTaskDialog(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Sub-task'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildSubTaskItem(BuildContext context, Task subTask) {
    final theme = Theme.of(context);
    final isCompleted = subTask.status == 'done';

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outline.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(8),
        color: isCompleted
            ? theme.colorScheme.primaryContainer.withOpacity(0.3)
            : theme.colorScheme.surface,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: Checkbox(
          value: isCompleted,
          onChanged: (value) {
            context.read<TaskBloc>().add(CompleteTaskEvent(subTask.id));
          },
        ),
        title: Text(
          subTask.title,
          style: theme.textTheme.bodyMedium?.copyWith(
            decoration: isCompleted ? TextDecoration.lineThrough : null,
            color: isCompleted ? theme.colorScheme.outline : null,
          ),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, size: 18),
          onPressed: () => _showDeleteConfirmation(context, subTask),
        ),
      ),
    );
  }

  void _showAddSubTaskDialog(BuildContext context) {
    final titleController = TextEditingController();
    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Sub-task'),
        content: TextField(
          controller: titleController,
          decoration: InputDecoration(
            hintText: 'Enter sub-task title',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
          maxLines: 2,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.isNotEmpty) {
                // This would be handled by the parent screen
                // For now, just close the dialog
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Feature: Add sub-task from detail screen'),
                  ),
                );
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, Task subTask) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Sub-task?'),
        content: Text('Delete "${subTask.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<TaskBloc>().add(DeleteTaskEvent(subTask.id));
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
