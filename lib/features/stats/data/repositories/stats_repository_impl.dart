import '../../domain/entities/task_stats.dart';
import '../../domain/entities/pomodoro_stats.dart';
import '../../domain/entities/habit_stats.dart';
import '../../domain/repositories/stats_repository.dart';
import '../dao/stats_dao.dart';

class StatsRepositoryImpl implements StatsRepository {
  final StatsDao statsDao;

  StatsRepositoryImpl(this.statsDao);

  @override
  Future<TaskStats> getTaskStats() async {
    final total = await statsDao.getTotalTasksCount();
    final completed = await statsDao.getCompletedTasksCount();
    final completedToday = await statsDao.getCompletedTasksCountByDate(
      DateTime.now(),
    );

    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final completedThisWeek = await statsDao.getCompletedTasksCountByDateRange(
      startOfWeek,
      now,
    );

    final startOfMonth = DateTime(now.year, now.month, 1);
    final completedThisMonth = await statsDao.getCompletedTasksCountByDateRange(
      startOfMonth,
      now,
    );

    final completionRate = total == 0 ? 0.0 : (completed / total);

    final last7Days = now.subtract(const Duration(days: 7));
    final dailyCompletion = await statsDao.getTasksCompletionByDay(
      last7Days,
      now,
    );

    final priorityBreakdown = await statsDao.getTasksCountByPriority();

    return TaskStats(
      totalTasks: total,
      completedTasks: completed,
      completedToday: completedToday,
      completedThisWeek: completedThisWeek,
      completedThisMonth: completedThisMonth,
      completionRate: completionRate,
      dailyCompletion: dailyCompletion,
      priorityBreakdown: priorityBreakdown,
    );
  }

  @override
  Future<PomodoroStats> getPomodoroStats() async {
    final totalSessions = await statsDao.getTotalPomodoroSessionsCount();
    final completedSessions = await statsDao
        .getCompletedPomodoroSessionsCount();
    final totalMinutes = await statsDao.getTotalPomodoroMinutes();

    final now = DateTime.now();
    final sessionsToday = await statsDao.getPomodoroSessionsByDate(now);
    final minutesToday = await statsDao.getPomodoroMinutesByDate(now);

    final last7Days = now.subtract(const Duration(days: 7));
    final dailyMinutes = await statsDao.getPomodoroMinutesByDateRange(
      last7Days,
      now,
    );
    final dailySessions = await statsDao.getPomodoroSessionsByDateRange(
      last7Days,
      now,
    );

    // Calculate weekly totals
    int weekSessions = 0;
    int weekMinutes = 0;
    for (var i = 0; i < 7; i++) {
      final date = now.subtract(Duration(days: i));
      weekSessions += dailySessions[date] ?? 0;
      weekMinutes += dailyMinutes[date] ?? 0;
    }

    return PomodoroStats(
      totalSessions: totalSessions,
      completedSessions: completedSessions,
      totalMinutes: totalMinutes,
      sessionsToday: sessionsToday,
      minutesToday: minutesToday,
      sessionsThisWeek: weekSessions,
      minutesThisWeek: weekMinutes,
      dailyMinutes: dailyMinutes,
      dailySessions: dailySessions,
    );
  }

  @override
  Future<HabitStats> getHabitStats() async {
    final totalHabits = await statsDao.getTotalHabitsCount();
    final activeHabits = await statsDao.getActiveHabitsCount();
    final completedToday = await statsDao.getCompletedHabitsToday();
    final completionRateToday = await statsDao.getHabitsCompletionRateToday();

    // Calculate this week stats
    final now = DateTime.now();

    int completedThisWeek = 0;
    for (var i = 0; i < 7; i++) {
      // This would need a separate query, for now estimate
      completedThisWeek += 0;
    }

    final habitCompletionRates = await statsDao.getHabitCompletionRates();
    final habitStreaks = await statsDao.getHabitStreaks();

    // Calculate weekly completion rate
    double completionRateThisWeek = 0.0;
    if (activeHabits > 0) {
      completionRateThisWeek = completedThisWeek / (activeHabits * 7);
    }

    return HabitStats(
      totalHabits: totalHabits,
      activeHabits: activeHabits,
      completedToday: completedToday,
      completionRateToday: completionRateToday,
      completedThisWeek: completedThisWeek,
      completionRateThisWeek: completionRateThisWeek,
      habitCompletionRates: habitCompletionRates,
      habitStreaks: habitStreaks,
    );
  }
}
