import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:uuid/uuid.dart';

import '../../../tasks/domain/entities/task.dart';
import '../../../tasks/presentation/bloc/task_bloc.dart';
import '../../domain/entities/daily_schedule_item.dart';
import '../bloc/daily_schedule_bloc.dart';
import '../bloc/daily_schedule_event.dart';
import '../bloc/daily_schedule_state.dart';
import '../widgets/task_picker_dialog.dart';

class DailyScheduleScreen extends StatefulWidget {
  const DailyScheduleScreen({Key? key}) : super(key: key);

  @override
  State<DailyScheduleScreen> createState() => _DailyScheduleScreenState();
}

class _DailyScheduleScreenState extends State<DailyScheduleScreen> {
  late DateTime _selectedDate;
  final Map<String, Task> _taskMap = {};
  String? _selectedStartTime;
  String? _selectedEndTime;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _loadInitialData();
    // Ensure tasks are loaded before showing TaskPickerDialog
    // so selecting a time range will proceed to task selection.
    context.read<TaskBloc>().add(LoadTasksEvent());
  }

  void _loadInitialData() {
    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
    context.read<DailyScheduleBloc>().add(LoadDailyScheduleEvent(dateStr));
  }

  String _getFormattedDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  void _showTimePickerDialog() {
    // Show the time picker and wait for returned start/end times.
    showDialog<Map<String, String>>(
      context: context,
      builder: (context) => const TimePickerDialog(),
    ).then((result) {
      if (result == null) return;
      setState(() {
        _selectedStartTime = result['start'];
        _selectedEndTime = result['end'];
      });
      _showTaskPickerDialog();
    });
  }

  void _showTaskPickerDialog() {
    if (_selectedStartTime == null || _selectedEndTime == null) {
      _resetTimeSelection();
      return;
    }

    final taskState = context.read<TaskBloc>().state;

    if (taskState is! TaskLoaded) {
      _showErrorDialog(
        'Tasks not loaded',
        'Please wait for tasks to load before scheduling.',
      );
      _resetTimeSelection();
      return;
    }

    final availableTasks = taskState.tasks
        .where((task) => task.status != 'done')
        .toList();

    if (availableTasks.isEmpty) {
      _showErrorDialog(
        'No available tasks',
        'All tasks are already completed. Create a new task first.',
      );
      _resetTimeSelection();
      return;
    }

    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => TaskPickerDialog(
        availableTasks: availableTasks,
        onTaskSelected: (selectedTask) {
          final scheduleItem = DailyScheduleItem(
            id: const Uuid().v4(),
            taskId: selectedTask.id,
            scheduledDate: _getFormattedDate(_selectedDate),
            startTime: _selectedStartTime!,
            endTime: _selectedEndTime!,
            completed: false,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );

          if (!mounted) return;
          context.read<DailyScheduleBloc>().add(
            AddTaskToScheduleEvent(scheduleItem),
          );

          _resetTimeSelection();
        },
      ),
    );
  }

  void _resetTimeSelection() {
    setState(() {
      _selectedStartTime = null;
      _selectedEndTime = null;
    });
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Schedule'),
        centerTitle: false,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Calendar
          Container(
            color: Colors.grey[50],
            padding: const EdgeInsets.all(8),
            child: TableCalendar(
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              focusedDay: _selectedDate,
              selectedDayPredicate: (day) => isSameDay(_selectedDate, day),
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDate = selectedDay;
                });
                _loadInitialData();
              },
              headerStyle: HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
                leftChevronIcon: const Icon(
                  Icons.chevron_left,
                  color: Colors.black87,
                  size: 24,
                ),
                rightChevronIcon: const Icon(
                  Icons.chevron_right,
                  color: Colors.black87,
                  size: 24,
                ),
                titleTextStyle: const TextStyle(
                  color: Colors.black87,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              calendarStyle: CalendarStyle(
                selectedDecoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  shape: BoxShape.circle,
                ),
                selectedTextStyle: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
                todayDecoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                todayTextStyle: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
                defaultTextStyle: const TextStyle(color: Colors.black87),
                weekendTextStyle: const TextStyle(color: Colors.black87),
                outsideTextStyle: const TextStyle(color: Colors.grey),
              ),
            ),
          ),
          // Timeline view
          Expanded(
            child: BlocBuilder<DailyScheduleBloc, DailyScheduleState>(
              builder: (context, state) {
                if (state is DailyScheduleLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is DailyScheduleLoaded) {
                  // Build task map for quick lookup from TaskBloc
                  _taskMap.clear();
                  final taskState = context.read<TaskBloc>().state;
                  if (taskState is TaskLoaded) {
                    for (final task in taskState.tasks) {
                      _taskMap[task.id] = task;
                    }
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      final dateStr = _getFormattedDate(_selectedDate);
                      context.read<DailyScheduleBloc>().add(
                        RefreshScheduleEvent(dateStr),
                      );
                    },
                    child: _buildTimelineView(state.scheduleItems),
                  );
                } else if (state is DailyScheduleError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error, size: 48, color: Colors.red[300]),
                        const SizedBox(height: 16),
                        Text('Error: ${state.message}'),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadInitialData,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                return const SizedBox();
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showTimePickerDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildTimelineView(List<DailyScheduleItem> scheduleItems) {
    // Sort by start time
    final sortedItems = List<DailyScheduleItem>.from(scheduleItems)
      ..sort((a, b) => a.startTime.compareTo(b.startTime));

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (sortedItems.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Column(
                    children: [
                      Icon(Icons.schedule, size: 64, color: Colors.grey[300]),
                      const SizedBox(height: 16),
                      Text(
                        'No tasks scheduled for this day',
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tap + to add a task',
                        style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...sortedItems.map((item) {
                final task = _taskMap[item.taskId];
                if (task == null) return const SizedBox();

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildScheduleItemCard(item, task),
                );
              }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleItemCard(DailyScheduleItem item, Task task) {
    final duration = item.getDurationMinutes();
    final durationText = duration < 60
        ? '${duration}m'
        : '${(duration ~/ 60)}h ${duration % 60}m';

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Checkbox(
                  value: item.completed,
                  onChanged: (value) {
                    context.read<DailyScheduleBloc>().add(
                      MarkScheduleCompleteEvent(item.id, value ?? false),
                    );
                  },
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          decoration: item.completed
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 14,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${item.startTime} - ${item.endTime} ($durationText)',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton(
                  onSelected: (value) {
                    if (value == 'delete') {
                      context.read<DailyScheduleBloc>().add(
                        RemoveFromScheduleEvent(item.id),
                      );
                    } else if (value == 'edit') {
                      // TODO: Implement edit functionality
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 18),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 18, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Delete', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (item.notes != null && item.notes!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8, left: 12),
                child: Text(
                  item.notes!,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class TimePickerDialog extends StatefulWidget {
  const TimePickerDialog({Key? key}) : super(key: key);

  @override
  State<TimePickerDialog> createState() => _TimePickerDialogState();
}

class _TimePickerDialogState extends State<TimePickerDialog> {
  late String _startTime;
  late String _endTime;

  @override
  void initState() {
    super.initState();
    _startTime = '09:00';
    _endTime = '10:00';
  }

  Future<void> _pickTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null) {
      final formattedTime =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      setState(() {
        if (isStart) {
          _startTime = formattedTime;
          // Ensure end time is after start time
          if (_endTime.compareTo(_startTime) <= 0) {
            // Add 1 hour to start time as end time
            final startHour = picked.hour;
            final endHour = (startHour + 1) % 24;
            _endTime =
                '${endHour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
          }
        } else {
          _endTime = formattedTime;
        }
      });
    }
  }

  bool _isValidTimeRange() {
    return _endTime.compareTo(_startTime) > 0;
  }

  String _getErrorMessage() {
    if (!_isValidTimeRange()) {
      return 'End time must be after start time';
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final isValid = _isValidTimeRange();

    return AlertDialog(
      title: const Text('Select Time Range'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Start Time Card
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Start Time',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _startTime,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _pickTime(true),
                    icon: const Icon(Icons.access_time),
                    label: const Text('Change'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // End Time Card
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'End Time',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _endTime,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _pickTime(false),
                    icon: const Icon(Icons.access_time),
                    label: const Text('Change'),
                  ),
                ],
              ),
            ),
          ),
          if (!isValid)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                children: [
                  Icon(Icons.warning, color: Colors.orange[700], size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _getErrorMessage(),
                      style: TextStyle(color: Colors.orange[700], fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: isValid
              ? () {
                  Navigator.pop(context, {
                    'start': _startTime,
                    'end': _endTime,
                  });
                }
              : null,
          child: const Text('Select'),
        ),
      ],
    );
  }
}
