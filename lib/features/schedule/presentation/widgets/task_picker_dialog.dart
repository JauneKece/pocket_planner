import 'package:flutter/material.dart';
import '../../../tasks/domain/entities/task.dart';

class TaskPickerDialog extends StatefulWidget {
  final List<Task> availableTasks;
  final Function(Task) onTaskSelected;

  const TaskPickerDialog({
    Key? key,
    required this.availableTasks,
    required this.onTaskSelected,
  }) : super(key: key);

  @override
  State<TaskPickerDialog> createState() => _TaskPickerDialogState();
}

class _TaskPickerDialogState extends State<TaskPickerDialog> {
  late TextEditingController _searchController;
  late List<Task> _filteredTasks;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _filteredTasks = widget.availableTasks;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _updateSearch(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredTasks = widget.availableTasks;
      } else {
        _filteredTasks = widget.availableTasks
            .where(
              (task) => task.title.toLowerCase().contains(query.toLowerCase()),
            )
            .toList();
      }
    });
  }

  String _getPriorityLabel(int priority) {
    switch (priority) {
      case 1:
        return 'Low';
      case 2:
        return 'Medium';
      case 3:
        return 'High';
      default:
        return 'Unknown';
    }
  }

  Color _getPriorityColor(int priority) {
    switch (priority) {
      case 1:
        return Colors.green;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Select Task'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Search box
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search tasks...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              onChanged: _updateSearch,
            ),
            const SizedBox(height: 16),
            // Task list
            if (_filteredTasks.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  _searchController.text.isEmpty
                      ? 'No tasks available'
                      : 'No tasks found',
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
              )
            else
              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _filteredTasks.length,
                  itemBuilder: (context, index) {
                    final task = _filteredTasks[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(task.title),
                      subtitle: Text(
                        task.description ?? 'No description',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _getPriorityColor(
                            task.priority,
                          ).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          _getPriorityLabel(task.priority),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: _getPriorityColor(task.priority),
                          ),
                        ),
                      ),
                      onTap: () {
                        widget.onTaskSelected(task);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
