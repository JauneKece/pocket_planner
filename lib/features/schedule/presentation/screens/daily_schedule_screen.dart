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
import '../widgets/hourly_timeline.dart';
import '../widgets/task_picker_dialog.dart';

class DailyScheduleScreen extends StatefulWidget {
  const DailyScheduleScreen({super.key});

  @override
  State<DailyScheduleScreen> createState() => _DailyScheduleScreenState();
}

class _DailyScheduleScreenState extends State<DailyScheduleScreen> {
  late DateTime _selectedDate;
  static const int _initialPage =
      1000; // Large center page index for infinite scrolling
  late PageController _weekPageController = PageController(
    initialPage: _initialPage,
  );
  final Map<String, Task> _taskMap = {};
  String? _selectedStartTime;
  String? _selectedEndTime;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _weekPageController = PageController(initialPage: _initialPage);
    _loadInitialData();
    // Ensure tasks are loaded before showing TaskPickerDialog
    context.read<TaskBloc>().add(LoadTasksEvent());
  }

  @override
  void dispose() {
    _weekPageController.dispose();
    super.dispose();
  }

  void _loadInitialData() {
    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
    context.read<DailyScheduleBloc>().add(LoadDailyScheduleEvent(dateStr));
  }

  String _getFormattedDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  void _showMonthPickerModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        DateTime tempFocusedDay = _selectedDate;
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Handle indicator
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Pilih Tanggal & Bulan',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TableCalendar(
                    firstDay: DateTime.utc(2020, 1, 1),
                    lastDay: DateTime.utc(2030, 12, 31),
                    focusedDay: tempFocusedDay,
                    selectedDayPredicate: (day) =>
                        isSameDay(_selectedDate, day),
                    onDaySelected: (selectedDay, focusedDay) {
                      setState(() {
                        _selectedDate = selectedDay;
                      });
                      _loadInitialData();
                      Navigator.pop(context);
                    },
                    onPageChanged: (focusedDay) {
                      setModalState(() {
                        tempFocusedDay = focusedDay;
                      });
                    },
                    headerStyle: const HeaderStyle(
                      formatButtonVisible: false,
                      titleCentered: true,
                      leftChevronIcon: Icon(Icons.chevron_left),
                      rightChevronIcon: Icon(Icons.chevron_right),
                      titleTextStyle: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    calendarStyle: CalendarStyle(
                      selectedDecoration: BoxDecoration(
                        color: Theme.of(context).primaryColor,
                        shape: BoxShape.circle,
                      ),
                      todayDecoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).primaryColor.withValues(alpha: 0.4),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            );
          },
        );
      },
    );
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

  Future<void> _showTaskPickerDialog() async {
    if (_selectedStartTime == null || _selectedEndTime == null) {
      _resetTimeSelection();
      return;
    }

    // Pre-check for time range conflict before opening task picker dialog
    final conflicts = await context
        .read<DailyScheduleBloc>()
        .checkScheduleConflicts
        .call(
          _getFormattedDate(_selectedDate),
          _selectedStartTime!,
          _selectedEndTime!,
        );

    if (conflicts.isNotEmpty) {
      _showErrorDialog(
        'Jadwal Bentrok!',
        'Slot waktu $_selectedStartTime - $_selectedEndTime bentrok dengan jadwal lain yang sudah ada.',
      );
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
            onPressed: () {
              Navigator.pop(context);
              // Ensure daily schedule stays loaded
              _loadInitialData();
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isToday = isSameDay(_selectedDate, DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: InkWell(
          onTap: _showMonthPickerModal,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.calendar_today_rounded, size: 20),
                const SizedBox(width: 8),
                Text(
                  DateFormat('MMMM yyyy').format(_selectedDate),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_drop_down, size: 20),
              ],
            ),
          ),
        ),
        actions: [
          if (!isToday)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton.icon(
                onPressed: () {
                  setState(() {
                    _selectedDate = DateTime.now();
                  });
                  _loadInitialData();
                },
                icon: const Icon(Icons.today_rounded, size: 18),
                label: const Text('Today'),
                style: TextButton.styleFrom(
                  foregroundColor: theme.primaryColor,
                ),
              ),
            ),
        ],
        centerTitle: false,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Google Calendar Style Horizontal Day Selector Strip
          _buildDaySelectorStrip(),

          // Divider
          Divider(height: 1, color: theme.dividerColor.withValues(alpha: 0.2)),

          // 24H Hourly Timeline
          Expanded(
            child: BlocConsumer<DailyScheduleBloc, DailyScheduleState>(
              listener: (context, state) {
                if (state is ConflictDetected) {
                  _showErrorDialog(
                    'Schedule Conflict!',
                    'The specified time conflicts with an existing schedule or time block on this date.',
                  );
                }
              },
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

                  // Build conflict map
                  final conflictHours = <int, bool>{};
                  for (final item in state.scheduleItems) {
                    final parts = item.startTime.split(':');
                    if (parts.isNotEmpty) {
                      final h = int.tryParse(parts.first);
                      if (h != null && item.completed == false) {
                        // Mark slot hours if needed
                      }
                    }
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      final dateStr = _getFormattedDate(_selectedDate);
                      context.read<DailyScheduleBloc>().add(
                        RefreshScheduleEvent(dateStr),
                      );
                    },
                    child: HourlyTimeline(
                      scheduleItems: state.scheduleItems,
                      taskMap: _taskMap,
                      conflictHours: conflictHours,
                      selectedDate: _selectedDate,
                      onAddTask: (hour) => () {
                        setState(() {
                          _selectedStartTime =
                              '${hour.toString().padLeft(2, '0')}:00';
                          _selectedEndTime =
                              '${(hour + 1).toString().padLeft(2, '0')}:00';
                        });
                        _showTaskPickerDialog();
                      },
                      onRemoveTask: (item) {
                        context.read<DailyScheduleBloc>().add(
                          RemoveFromScheduleEvent(item.id),
                        );
                      },
                      onCompleteTask: (itemId, completed) {
                        context.read<DailyScheduleBloc>().add(
                          MarkScheduleCompleteEvent(itemId, completed),
                        );
                      },
                    ),
                  );
                } else if (state is DailyScheduleError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 48,
                          color: Colors.red[300],
                        ),
                        const SizedBox(height: 16),
                        Text('Error: ${state.message}'),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadInitialData,
                          child: const Text('Try Again'),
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showTimePickerDialog,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Schedule'),
      ),
    );
  }

  Widget _buildDaySelectorStrip() {
    final theme = Theme.of(context);

    return SizedBox(
      height: 75,
      child: PageView.builder(
        controller: _weekPageController,
        onPageChanged: (pageIndex) {
          final weekOffset = pageIndex - _initialPage;
          final newDate = DateTime.now().add(Duration(days: weekOffset * 7));
          setState(() {
            _selectedDate = newDate;
          });
          _loadInitialData();
        },
        itemBuilder: (context, pageIndex) {
          final weekOffset = pageIndex - _initialPage;
          final baseDate = DateTime.now().add(Duration(days: weekOffset * 7));
          final startOfWeek = baseDate.subtract(
            Duration(days: baseDate.weekday - 1),
          );
          final days = List.generate(
            7,
            (index) => startOfWeek.add(Duration(days: index)),
          );

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: days.map((day) {
                final isSelected = isSameDay(day, _selectedDate);
                final isToday = isSameDay(day, DateTime.now());
                final dayName = DateFormat(
                  'E',
                ).format(day).substring(0, 1); // M, T, W...

                return InkWell(
                  onTap: () {
                    setState(() {
                      _selectedDate = day;
                    });
                    _loadInitialData();
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? theme.primaryColor
                          : (isToday
                                ? theme.primaryColor.withValues(alpha: 0.12)
                                : null),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          dayName,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : (isToday
                                      ? theme.primaryColor
                                      : Colors.grey[600]),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white.withValues(alpha: 0.2)
                                : Colors.transparent,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${day.day}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? Colors.white
                                  : (isToday
                                        ? theme.primaryColor
                                        : theme.textTheme.bodyMedium?.color),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          );
        },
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
              }),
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
  const TimePickerDialog({super.key});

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
      contentPadding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.85,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Start Time Card
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Theme.of(
                    context,
                  ).colorScheme.primary.withValues(alpha: 0.2),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Start Time',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          _startTime,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  FilledButton.tonalIcon(
                    onPressed: () => _pickTime(true),
                    icon: const Icon(Icons.edit_calendar, size: 14),
                    label: const Text('Change', style: TextStyle(fontSize: 12)),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // End Time Card
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Theme.of(
                    context,
                  ).colorScheme.primary.withValues(alpha: 0.2),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'End Time',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          _endTime,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  FilledButton.tonalIcon(
                    onPressed: () => _pickTime(false),
                    icon: const Icon(Icons.edit_calendar, size: 14),
                    label: const Text('Change', style: TextStyle(fontSize: 12)),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (!isValid)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    Icon(Icons.warning, color: Colors.orange[700], size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _getErrorMessage(),
                        style: TextStyle(
                          color: Colors.orange[700],
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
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
