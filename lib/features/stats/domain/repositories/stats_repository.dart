import '../entities/task_stats.dart';
import '../entities/pomodoro_stats.dart';
import '../entities/habit_stats.dart';

abstract class StatsRepository {
  Future<TaskStats> getTaskStats();
  Future<PomodoroStats> getPomodoroStats();
  Future<HabitStats> getHabitStats();
}
