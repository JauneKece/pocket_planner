import 'package:sqflite/sqflite.dart';
import '../../domain/entities/habit_log.dart';
import '../../../../core/database/database_helper.dart';

class HabitLogDao {
  final DatabaseHelper databaseHelper;

  HabitLogDao(this.databaseHelper);

  Future<List<HabitLog>> getLogsByHabitId(String habitId) async {
    final db = await databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'habit_logs',
      where: 'habit_id = ?',
      whereArgs: [habitId],
      orderBy: 'log_date DESC',
    );
    return List.generate(maps.length, (i) => _mapToHabitLog(maps[i]));
  }

  Future<List<HabitLog>> getLogsByDateRange(
    String habitId,
    String startDate,
    String endDate,
  ) async {
    final db = await databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'habit_logs',
      where: 'habit_id = ? AND log_date >= ? AND log_date <= ?',
      whereArgs: [habitId, startDate, endDate],
      orderBy: 'log_date DESC',
    );
    return List.generate(maps.length, (i) => _mapToHabitLog(maps[i]));
  }

  Future<HabitLog?> getLogByDate(String habitId, String date) async {
    final db = await databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'habit_logs',
      where: 'habit_id = ? AND log_date = ?',
      whereArgs: [habitId, date],
    );
    if (maps.isEmpty) return null;
    return _mapToHabitLog(maps.first);
  }

  Future<void> insertLog(HabitLog log) async {
    final db = await databaseHelper.database;
    await db.insert(
      'habit_logs',
      _logToMap(log),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateLog(HabitLog log) async {
    final db = await databaseHelper.database;
    await db.update(
      'habit_logs',
      _logToMap(log),
      where: 'id = ?',
      whereArgs: [log.id],
    );
  }

  Future<void> deleteLog(String id) async {
    final db = await databaseHelper.database;
    await db.delete('habit_logs', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> getStreakCount(String habitId) async {
    final db = await databaseHelper.database;

    // Get all completed logs ordered by date DESC
    final List<Map<String, dynamic>> maps = await db.query(
      'habit_logs',
      where: 'habit_id = ? AND completed = 1',
      whereArgs: [habitId],
      orderBy: 'log_date DESC',
    );

    if (maps.isEmpty) return 0;

    int streak = 0;
    final today = DateTime.now();
    var currentDate = DateTime(today.year, today.month, today.day);

    for (final map in maps) {
      final logDateStr = map['log_date'] as String; // YYYY-MM-DD format
      final logDate = DateTime.parse(logDateStr);
      final normalizedLogDate = DateTime(
        logDate.year,
        logDate.month,
        logDate.day,
      );

      // Check if log date matches expected date (today, yesterday, etc.)
      if (normalizedLogDate == currentDate) {
        streak++;
        currentDate = currentDate.subtract(const Duration(days: 1));
      } else {
        // Streak broken if date is not consecutive
        break;
      }
    }

    return streak;
  }

  Future<int> getCompletionRate(String habitId, int daysBack) async {
    final db = await databaseHelper.database;
    final startDate = DateTime.now().subtract(Duration(days: daysBack));
    final dateStr =
        '${startDate.year}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}';

    final result = await db.rawQuery(
      'SELECT COUNT(*) as completed FROM habit_logs WHERE habit_id = ? AND completed = 1 AND log_date >= ?',
      [habitId, dateStr],
    );

    if (result.isEmpty) return 0;

    final completed = result.first['completed'];
    return (completed as int?) ?? 0;
  }

  HabitLog _mapToHabitLog(Map<String, dynamic> map) {
    return HabitLog(
      id: map['id'],
      habitId: map['habit_id'],
      logDate: map['log_date'],
      completed: map['completed'] == 1,
      note: map['note'],
    );
  }

  Map<String, dynamic> _logToMap(HabitLog log) {
    return {
      'id': log.id,
      'habit_id': log.habitId,
      'log_date': log.logDate,
      'completed': log.completed ? 1 : 0,
      'note': log.note,
    };
  }
}
