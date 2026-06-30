import 'package:flutter/material.dart';
import 'features/tasks/presentation/screens/task_list_screen.dart';
import 'features/matrix/presentation/screens/eisenhower_matrix_screen.dart';
import 'features/calendar/presentation/screens/daily_calendar_screen.dart';
import 'features/pomodoro/presentation/screens/pomodoro_screen.dart';
import 'features/stats/presentation/screens/stats_screen.dart';
import 'features/categories/presentation/screens/category_management_screen.dart';
import 'features/schedule/presentation/screens/daily_schedule_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const TaskListScreen(),
    const EisenhowerMatrixScreen(),
    const DailyCalendarScreen(),
    const PomodoroScreen(),
    const StatsScreen(),
    const CategoryManagementScreen(),
    const DailyScheduleScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Tasks'),
          BottomNavigationBarItem(icon: Icon(Icons.grid_3x3), label: 'Matrix'),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Calendar',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.timer), label: 'Pomodoro'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Stats'),
          BottomNavigationBarItem(
            icon: Icon(Icons.folder),
            label: 'Categories',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.schedule),
            label: 'Schedule',
          ),
        ],
      ),
    );
  }
}
