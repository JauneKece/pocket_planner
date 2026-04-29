import '../entities/habit.dart';
import '../entities/habit_log.dart';

abstract class HabitRepository {
  Future<List<Habit>> getAllHabits();
  Future<List<Habit>> getActiveHabits();
  Future<Habit?> getHabitById(String id);
  Future<void> createHabit(Habit habit);
  Future<void> updateHabit(Habit habit);
  Future<void> deleteHabit(String id);
  Future<void> toggleHabitActive(String id, bool active);

  // Habit Log operations
  Future<List<HabitLog>> getHabitLogs(String habitId);
  Future<void> logHabitCompletion(HabitLog log);
  Future<int> getHabitStreak(String habitId);
  Future<int> getCompletionRate(String habitId, int daysBack);
}
