import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/stats_bloc.dart';
import '../widgets/stat_card.dart';
import '../widgets/task_completion_chart.dart';
import '../widgets/pomodoro_sessions_chart.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({Key? key}) : super(key: key);

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_onTabChanged);

    // Load stats when screen initializes
    context.read<StatsBloc>().add(const LoadStatsEvent('daily'));
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    final tabs = ['daily', 'weekly', 'monthly'];
    if (_tabController.indexIsChanging) {
      context.read<StatsBloc>().add(LoadStatsEvent(tabs[_tabController.index]));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Daily'),
            Tab(text: 'Weekly'),
            Tab(text: 'Monthly'),
          ],
        ),
      ),
      body: BlocBuilder<StatsBloc, StatsState>(
        builder: (context, state) {
          if (state is StatsLoadingState) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is StatsLoadedState) {
            return RefreshIndicator(
              onRefresh: () async {
                context.read<StatsBloc>().add(const RefreshStatsEvent());
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Task Stats Section
                      _buildSectionTitle('Task Statistics'),
                      const SizedBox(height: 12),
                      _buildTaskStatsGrid(state.taskStats),
                      const SizedBox(height: 24),

                      // Task Completion Chart
                      _buildSectionTitle('Tasks Completed (Last 7 Days)'),
                      const SizedBox(height: 12),
                      TaskCompletionChart(
                        dailyCompletion: state.taskStats.dailyCompletion,
                      ),
                      const SizedBox(height: 24),

                      // Pomodoro Stats Section
                      _buildSectionTitle('Pomodoro Statistics'),
                      const SizedBox(height: 12),
                      _buildPomodoroStatsGrid(state.pomodoroStats),
                      const SizedBox(height: 24),

                      // Pomodoro Chart
                      _buildSectionTitle('Pomodoro Sessions (Last 7 Days)'),
                      const SizedBox(height: 12),
                      PomodoroSessionsChart(
                        dailySessions: state.pomodoroStats.dailySessions,
                      ),
                      const SizedBox(height: 24),

                      // Habit Stats Section (Coming Soon)
                      _buildSectionTitle('Habit Statistics'),
                      const SizedBox(height: 12),
                      _buildHabitComingSoonCard(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            );
          } else if (state is StatsErrorState) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, size: 48, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(state.message),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        context.read<StatsBloc>().add(
                          const RefreshStatsEvent(),
                        );
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          return const Center(child: Text('No data available'));
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(
        context,
      ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
    );
  }

  Widget _buildTaskStatsGrid(dynamic taskStats) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'Completed Today',
                value: taskStats.completedToday.toString(),
                icon: Icons.check_circle,
                color: Colors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatCard(
                label: 'This Week',
                value: taskStats.completedThisWeek.toString(),
                icon: Icons.calendar_today,
                color: Colors.blue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'Total Completed',
                value: taskStats.completedTasks.toString(),
                icon: Icons.done_all,
                color: Colors.purple,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatCard(
                label: 'Completion Rate',
                value:
                    '${(taskStats.completionRate * 100).toStringAsFixed(1)}%',
                icon: Icons.trending_up,
                color: Colors.orange,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPomodoroStatsGrid(dynamic pomodoroStats) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'Sessions Today',
                value: pomodoroStats.sessionsToday.toString(),
                icon: Icons.timer,
                color: Colors.red,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatCard(
                label: 'Minutes Today',
                value: '${pomodoroStats.minutesToday}m',
                icon: Icons.hourglass_bottom,
                color: Colors.red[300] ?? Colors.red,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'Sessions This Week',
                value: pomodoroStats.sessionsThisWeek.toString(),
                icon: Icons.calendar_today,
                color: Colors.indigo,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatCard(
                label: 'Total Sessions',
                value: pomodoroStats.totalSessions.toString(),
                icon: Icons.done_all,
                color: Colors.teal,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHabitComingSoonCard() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  color: colorScheme.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Habit Analytics',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Statistik & grafik performa kebiasaan harian akan hadir bersama rilis fitur Habit Tracker.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'COMING SOON',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHabitStatsGrid(dynamic habitStats) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'Habits Completed Today',
                value: habitStats.completedToday.toString(),
                icon: Icons.check_circle,
                color: Colors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatCard(
                label: 'Active Habits',
                value: habitStats.activeHabits.toString(),
                icon: Icons.whatshot,
                color: Colors.orange,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'Today\'s Completion',
                value:
                    '${(habitStats.completionRateToday * 100).toStringAsFixed(1)}%',
                icon: Icons.trending_up,
                color: Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatCard(
                label: 'Weekly Completion',
                value:
                    '${(habitStats.completionRateThisWeek * 100).toStringAsFixed(1)}%',
                icon: Icons.bar_chart,
                color: Colors.purple,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
