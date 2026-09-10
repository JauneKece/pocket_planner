import 'package:flutter/material.dart';
import 'features/tasks/presentation/screens/task_list_screen.dart';
import 'features/matrix/presentation/screens/eisenhower_matrix_screen.dart';
import 'features/calendar/presentation/screens/daily_calendar_screen.dart';
import 'features/pomodoro/presentation/screens/pomodoro_screen.dart';
import 'features/stats/presentation/screens/stats_screen.dart';
import 'features/categories/presentation/screens/category_management_screen.dart';
import 'features/schedule/presentation/screens/daily_schedule_screen.dart';
import 'features/habits/presentation/screens/habit_coming_soon_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _selectedIndex = 0;
  }

  final List<Widget> _pages = [
    const CombinedTaskScreen(),
    const CombinedScheduleScreen(),
    const PomodoroScreen(),
    const CombinedMoreScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    // Safety check to avoid index out of bounds exception
    final safeIndex = _selectedIndex.clamp(0, _pages.length - 1);

    return Scaffold(
      body: IndexedStack(
        index: safeIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        key: ValueKey('nav_bar_$safeIndex'),
        selectedIndex: safeIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.check_circle_outline),
            selectedIcon: Icon(Icons.check_circle),
            label: 'Tasks',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_today_outlined),
            selectedIcon: Icon(Icons.calendar_today),
            label: 'Schedule',
          ),
          NavigationDestination(
            icon: Icon(Icons.timer_outlined),
            selectedIcon: Icon(Icons.timer),
            label: 'Focus',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view),
            label: 'More',
          ),
        ],
      ),
    );
  }
}

/// Tab 1: Task List & Eisenhower Matrix
class CombinedTaskScreen extends StatelessWidget {
  const CombinedTaskScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Task Management'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.list), text: 'Task List'),
              Tab(icon: Icon(Icons.grid_3x3), text: 'Priority Matrix'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            TaskListScreen(),
            EisenhowerMatrixScreen(),
          ],
        ),
      ),
    );
  }
}

/// Tab 2: Time Blocking Calendar & Daily Schedule
class CombinedScheduleScreen extends StatelessWidget {
  const CombinedScheduleScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Schedule & Calendar'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.access_time), text: 'Time Blocking'),
              Tab(icon: Icon(Icons.schedule), text: 'Daily Schedule'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            DailyCalendarScreen(),
            DailyScheduleScreen(),
          ],
        ),
      ),
    );
  }
}

/// Tab 4: Habits, Statistics & Category Management
class CombinedMoreScreen extends StatelessWidget {
  const CombinedMoreScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Habits, Stats & Categories'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.repeat), text: 'Habits'),
              Tab(icon: Icon(Icons.bar_chart), text: 'Statistics'),
              Tab(icon: Icon(Icons.folder), text: 'Categories'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            HabitComingSoonScreen(),
            StatsScreen(),
            CategoryManagementScreen(),
          ],
        ),
      ),
    );
  }
}

