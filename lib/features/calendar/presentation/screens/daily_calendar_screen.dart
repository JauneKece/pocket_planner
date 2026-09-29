import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../bloc/calendar_bloc.dart';
import '../widgets/time_block_card.dart';
import 'add_edit_time_block_screen.dart';

class DailyCalendarScreen extends StatefulWidget {
  const DailyCalendarScreen({super.key});

  @override
  State<DailyCalendarScreen> createState() => _DailyCalendarScreenState();
}

class _DailyCalendarScreenState extends State<DailyCalendarScreen> {
  late DateTime _selectedDate;
  static const int _initialPage = 1000;
  late PageController _weekPageController = PageController(
    initialPage: _initialPage,
  );

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _weekPageController = PageController(initialPage: _initialPage);
    context.read<CalendarBloc>().add(LoadTimeBlocksByDateEvent(_selectedDate));
  }

  @override
  void dispose() {
    _weekPageController.dispose();
    super.dispose();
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
                      context.read<CalendarBloc>().add(
                        LoadTimeBlocksByDateEvent(_selectedDate),
                      );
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
                const Icon(Icons.view_timeline_rounded, size: 20),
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
                  context.read<CalendarBloc>().add(
                    LoadTimeBlocksByDateEvent(_selectedDate),
                  );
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

          Divider(height: 1, color: theme.dividerColor.withValues(alpha: 0.2)),

          // Time Blocks List
          Expanded(
            child: BlocConsumer<CalendarBloc, CalendarState>(
              listener: (context, state) {
                if (state is ConflictDetected) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Schedule conflict detected!'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                }
              },
              builder: (context, state) {
                if (state is CalendarLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is TimeBlocksLoaded) {
                  return RefreshIndicator(
                    onRefresh: () async {
                      context.read<CalendarBloc>().add(
                        LoadTimeBlocksByDateEvent(_selectedDate),
                      );
                    },
                    child: TimeBlockTimeline(
                      blocks: state.timeBlocks,
                      onBlockTap: (block) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) =>
                                AddEditTimeBlockScreen(block: block),
                          ),
                        );
                      },
                      onBlockDelete: (block) {
                        context.read<CalendarBloc>().add(
                          DeleteTimeBlockEvent(block.id),
                        );
                      },
                    ),
                  );
                } else if (state is CalendarError) {
                  return Center(child: Text('Error: ${state.message}'));
                }
                return const Center(child: CircularProgressIndicator());
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) =>
                  AddEditTimeBlockScreen(initialDate: _selectedDate),
            ),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Time Block'),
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
          context.read<CalendarBloc>().add(
            LoadTimeBlocksByDateEvent(_selectedDate),
          );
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
                final dayName = DateFormat('E').format(day).substring(0, 1);

                return InkWell(
                  onTap: () {
                    setState(() {
                      _selectedDate = day;
                    });
                    context.read<CalendarBloc>().add(
                      LoadTimeBlocksByDateEvent(_selectedDate),
                    );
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
}
