import '../../domain/entities/habit.dart';
import '../../domain/entities/habit_log.dart';
import '../../domain/repositories/habit_repository.dart';
import '../dao/habit_dao.dart';
import '../dao/habit_log_dao.dart';

class HabitRepositoryImpl implements HabitRepository {
  final HabitDao habitDao;
  final HabitLogDao habitLogDao;

  HabitRepositoryImpl({required this.habitDao, required this.habitLogDao});

  @override
  Future<List<Habit>> getAllHabits() async {
    return await habitDao.getAllHabits();
  }

  @override
  Future<List<Habit>> getActiveHabits() async {
    return await habitDao.getActiveHabits();
  }

  @override
  Future<Habit?> getHabitById(String id) async {
    return await habitDao.getHabitById(id);
  }

  @override
  Future<void> createHabit(Habit habit) async {
    await habitDao.insertHabit(habit);
  }

  @override
  Future<void> updateHabit(Habit habit) async {
    await habitDao.updateHabit(habit);
  }

  @override
  Future<void> deleteHabit(String id) async {
    await habitDao.deleteHabit(id);
  }

  @override
  Future<void> toggleHabitActive(String id, bool active) async {
    await habitDao.toggleHabitActive(id, active);
  }

  @override
  Future<List<HabitLog>> getHabitLogs(String habitId) async {
    return await habitLogDao.getLogsByHabitId(habitId);
  }

  @override
  Future<void> logHabitCompletion(HabitLog log) async {
    await habitLogDao.insertLog(log);
  }

  @override
  Future<int> getHabitStreak(String habitId) async {
    return await habitLogDao.getStreakCount(habitId);
  }

  @override
  Future<int> getCompletionRate(String habitId, int daysBack) async {
    return await habitLogDao.getCompletionRate(habitId, daysBack);
  }
}
