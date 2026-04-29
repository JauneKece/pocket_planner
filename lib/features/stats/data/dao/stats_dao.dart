import 'package:sqflite/sqflite.dart';
import '../../../../core/database/database_helper.dart';

class StatsDao {
  final DatabaseHelper databaseHelper;

  StatsDao(this.databaseHelper);

  // Task Statistics
  Future<int> getTotalTasksCount() async {
    final db = await databaseHelper.database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM tasks');
    return result.first['count'] as int? ?? 0;
  }

  Future<int> getCompletedTasksCount() async {
    final db = await databaseHelper.database;
    final result = await db.rawQuery(
      "SELECT COUNT(*) as count FROM tasks WHERE status = 'done'",
    );
    return result.first['count'] as int? ?? 0;
  }

  Future<int> getCompletedTasksCountByDate(DateTime date) async {
    final db = await databaseHelper.database;
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    final result = await db.rawQuery(
      "SELECT COUNT(*) as count FROM tasks WHERE status = 'done' AND updated_at >= ? AND updated_at < ?",
      [startOfDay.millisecondsSinceEpoch, endOfDay.millisecondsSinceEpoch],
    );
    return result.first['count'] as int? ?? 0;
  }

  Future<int> getCompletedTasksCountByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await databaseHelper.database;
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(
      endDate.year,
      endDate.month,
      endDate.day,
    ).add(const Duration(days: 1));
    final result = await db.rawQuery(
      "SELECT COUNT(*) as count FROM tasks WHERE status = 'done' AND updated_at >= ? AND updated_at < ?",
      [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
    );
    return result.first['count'] as int? ?? 0;
  }

  Future<Map<DateTime, int>> getTasksCompletionByDay(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await databaseHelper.database;
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59);

    final result = await db.rawQuery(
      '''
      SELECT 
        DATE(updated_at / 1000, 'unixepoch') as date,
        COUNT(*) as count
      FROM tasks 
      WHERE status = 'done' AND updated_at >= ? AND updated_at <= ?
      GROUP BY DATE(updated_at / 1000, 'unixepoch')
      ORDER BY date
      ''',
      [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
    );

    final Map<DateTime, int> data = {};
    for (var row in result) {
      final dateStr = row['date'] as String;
      final parts = dateStr.split('-');
      final date = DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );
      data[date] = row['count'] as int? ?? 0;
    }
    return data;
  }

  Future<Map<String, int>> getTasksCountByPriority() async {
    final db = await databaseHelper.database;
    final result = await db.rawQuery('''
      SELECT priority, COUNT(*) as count 
      FROM tasks 
      WHERE status = 'done'
      GROUP BY priority
      ''');

    final Map<String, int> data = {};
    for (var row in result) {
      final priority = row['priority'] as int? ?? 0;
      String label;
      switch (priority) {
        case 1:
          label = 'Low';
          break;
        case 2:
          label = 'Medium';
          break;
        case 3:
          label = 'High';
          break;
        default:
          label = 'Unknown';
      }
      data[label] = row['count'] as int? ?? 0;
    }
    return data;
  }

  // Pomodoro Statistics
  Future<int> getTotalPomodoroSessionsCount() async {
    final db = await databaseHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM pomodoro_sessions',
    );
    return result.first['count'] as int? ?? 0;
  }

  Future<int> getCompletedPomodoroSessionsCount() async {
    final db = await databaseHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM pomodoro_sessions WHERE completed = 1',
    );
    return result.first['count'] as int? ?? 0;
  }

  Future<int> getTotalPomodoroMinutes() async {
    final db = await databaseHelper.database;
    final result = await db.rawQuery('''
      SELECT COALESCE(SUM(duration), 0) as total 
      FROM pomodoro_sessions 
      WHERE completed = 1
      ''');
    final totalSeconds = result.first['total'] as int? ?? 0;
    return (totalSeconds / 60).toInt();
  }

  Future<int> getPomodoroSessionsByDate(DateTime date) async {
    final db = await databaseHelper.database;
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM pomodoro_sessions WHERE completed = 1 AND start_time >= ? AND start_time < ?',
      [startOfDay.millisecondsSinceEpoch, endOfDay.millisecondsSinceEpoch],
    );
    return result.first['count'] as int? ?? 0;
  }

  Future<int> getPomodoroMinutesByDate(DateTime date) async {
    final db = await databaseHelper.database;
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    final result = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(duration), 0) as total 
      FROM pomodoro_sessions 
      WHERE completed = 1 AND start_time >= ? AND start_time < ?
      ''',
      [startOfDay.millisecondsSinceEpoch, endOfDay.millisecondsSinceEpoch],
    );
    final totalSeconds = result.first['total'] as int? ?? 0;
    return (totalSeconds / 60).toInt();
  }

  Future<Map<DateTime, int>> getPomodoroSessionsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await databaseHelper.database;
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59);

    final result = await db.rawQuery(
      '''
      SELECT 
        DATE(start_time / 1000, 'unixepoch') as date,
        COUNT(*) as count
      FROM pomodoro_sessions 
      WHERE completed = 1 AND start_time >= ? AND start_time <= ?
      GROUP BY DATE(start_time / 1000, 'unixepoch')
      ORDER BY date
      ''',
      [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
    );

    final Map<DateTime, int> data = {};
    for (var row in result) {
      final dateStr = row['date'] as String;
      final parts = dateStr.split('-');
      final date = DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );
      data[date] = row['count'] as int? ?? 0;
    }
    return data;
  }

  Future<Map<DateTime, int>> getPomodoroMinutesByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await databaseHelper.database;
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59);

    final result = await db.rawQuery(
      '''
      SELECT 
        DATE(start_time / 1000, 'unixepoch') as date,
        COALESCE(SUM(duration), 0) as total
      FROM pomodoro_sessions 
      WHERE completed = 1 AND start_time >= ? AND start_time <= ?
      GROUP BY DATE(start_time / 1000, 'unixepoch')
      ORDER BY date
      ''',
      [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
    );

    final Map<DateTime, int> data = {};
    for (var row in result) {
      final dateStr = row['date'] as String;
      final parts = dateStr.split('-');
      final date = DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );
      final totalSeconds = row['total'] as int? ?? 0;
      final minutes = (totalSeconds / 60).toInt();
      data[date] = minutes;
    }
    return data;
  }

  // Habit Statistics
  Future<int> getTotalHabitsCount() async {
    final db = await databaseHelper.database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM habits');
    return result.first['count'] as int? ?? 0;
  }

  Future<int> getActiveHabitsCount() async {
    final db = await databaseHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM habits WHERE active = 1',
    );
    return result.first['count'] as int? ?? 0;
  }

  Future<int> getCompletedHabitsToday() async {
    final db = await databaseHelper.database;
    final today = DateTime.now();
    final dateStr =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    final result = await db.rawQuery(
      '''
      SELECT COUNT(DISTINCT habit_id) as count 
      FROM habit_logs 
      WHERE log_date = ? AND completed = 1
      ''',
      [dateStr],
    );
    return result.first['count'] as int? ?? 0;
  }

  Future<double> getHabitsCompletionRateToday() async {
    final db = await databaseHelper.database;
    final today = DateTime.now();
    final dateStr =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    final result = await db.rawQuery(
      '''
      SELECT 
        COUNT(CASE WHEN completed = 1 THEN 1 END) as completed,
        COUNT(*) as total
      FROM habit_logs 
      WHERE log_date = ?
      ''',
      [dateStr],
    );

    final completed = result.first['completed'] as int? ?? 0;
    final total = result.first['total'] as int? ?? 0;

    if (total == 0) return 0.0;
    return completed / total;
  }

  Future<Map<String, double>> getHabitCompletionRates() async {
    final db = await databaseHelper.database;
    final result = await db.rawQuery('''
      SELECT 
        h.id,
        COUNT(CASE WHEN hl.completed = 1 THEN 1 END) as completed,
        COUNT(hl.id) as total
      FROM habits h
      LEFT JOIN habit_logs hl ON h.id = hl.habit_id
      WHERE h.active = 1
      GROUP BY h.id
      ''');

    final Map<String, double> rates = {};
    for (var row in result) {
      final habitId = row['id'] as String;
      final completed = row['completed'] as int? ?? 0;
      final total = row['total'] as int? ?? 0;

      if (total == 0) {
        rates[habitId] = 0.0;
      } else {
        rates[habitId] = completed / total;
      }
    }
    return rates;
  }

  Future<Map<String, int>> getHabitStreaks() async {
    final db = await databaseHelper.database;
    final result = await db.rawQuery('''
      SELECT 
        h.id,
        COUNT(*) as streak
      FROM habits h
      LEFT JOIN habit_logs hl ON h.id = hl.habit_id
      WHERE h.active = 1 AND hl.completed = 1
      GROUP BY h.id
      ''');

    final Map<String, int> streaks = {};
    for (var row in result) {
      final habitId = row['id'] as String;
      streaks[habitId] = row['streak'] as int? ?? 0;
    }
    return streaks;
  }
}
