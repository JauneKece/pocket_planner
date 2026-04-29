import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:table_calendar/table_calendar.dart';
import '../bloc/calendar_bloc.dart';
import '../widgets/time_block_card.dart';
import 'add_edit_time_block_screen.dart';

class DailyCalendarScreen extends StatefulWidget {
  const DailyCalendarScreen({Key? key}) : super(key: key);

  @override
  State<DailyCalendarScreen> createState() => _DailyCalendarScreenState();
}

class _DailyCalendarScreenState extends State<DailyCalendarScreen> {
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    context.read<CalendarBloc>().add(LoadTimeBlocksByDateEvent(_selectedDate));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Time Blocking'), centerTitle: false),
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
                context.read<CalendarBloc>().add(
                  LoadTimeBlocksByDateEvent(_selectedDate),
                );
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
          // Time Blocks
          Expanded(
            child: BlocBuilder<CalendarBloc, CalendarState>(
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
                } else if (state is ConflictDetected) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.warning,
                          size: 48,
                          color: Colors.orange,
                        ),
                        const SizedBox(height: 16),
                        const Text('Time Conflict Detected!'),
                        const SizedBox(height: 8),
                        Text(
                          'This time block conflicts with existing blocks',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            context.read<CalendarBloc>().add(
                              LoadTimeBlocksByDateEvent(_selectedDate),
                            );
                          },
                          child: const Text('Go Back'),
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
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) =>
                  AddEditTimeBlockScreen(initialDate: _selectedDate),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
