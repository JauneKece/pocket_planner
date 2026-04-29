import 'package:sqflite/sqflite.dart';
import '../../../../core/database/database_helper.dart';
import '../../domain/entities/pomodoro_session.dart';

class PomodoroSessionDao {
  final DatabaseHelper databaseHelper;

  PomodoroSessionDao(this.databaseHelper);

  Future<PomodoroSession> insertSession(PomodoroSession session) async {
    final db = await databaseHelper.database;
    await db.insert('pomodoro_sessions', {
      'id': session.id,
      'task_id': session.taskId,
      'start_time': session.startTime.millisecondsSinceEpoch,
      'end_time': session.endTime?.millisecondsSinceEpoch,
      'duration': session.duration,
      'completed': session.completed ? 1 : 0,
    });
    return session;
  }

  Future<bool> updateSession(PomodoroSession session) async {
    final db = await databaseHelper.database;
    final rowsAffected = await db.update(
      'pomodoro_sessions',
      {
        'id': session.id,
        'task_id': session.taskId,
        'start_time': session.startTime.millisecondsSinceEpoch,
        'end_time': session.endTime?.millisecondsSinceEpoch,
        'duration': session.duration,
        'completed': session.completed ? 1 : 0,
      },
      where: 'id = ?',
      whereArgs: [session.id],
    );
    return rowsAffected > 0;
  }

  Future<bool> deleteSession(String sessionId) async {
    final db = await databaseHelper.database;
    final rowsAffected = await db.delete(
      'pomodoro_sessions',
      where: 'id = ?',
      whereArgs: [sessionId],
    );
    return rowsAffected > 0;
  }

  Future<PomodoroSession?> getSessionById(String sessionId) async {
    final db = await databaseHelper.database;
    final maps = await db.query(
      'pomodoro_sessions',
      where: 'id = ?',
      whereArgs: [sessionId],
    );
    if (maps.isEmpty) {
      return null;
    }
    return _mapToSession(maps.first);
  }

  Future<List<PomodoroSession>> getAllSessions() async {
    final db = await databaseHelper.database;
    final maps = await db.query(
      'pomodoro_sessions',
      orderBy: 'start_time DESC',
    );
    return maps.map((map) => _mapToSession(map)).toList();
  }

  Future<List<PomodoroSession>> getSessionsByTaskId(String taskId) async {
    final db = await databaseHelper.database;
    final maps = await db.query(
      'pomodoro_sessions',
      where: 'task_id = ?',
      whereArgs: [taskId],
      orderBy: 'start_time DESC',
    );
    return maps.map((map) => _mapToSession(map)).toList();
  }

  Future<List<PomodoroSession>> getSessionsByDate(DateTime date) async {
    final db = await databaseHelper.database;
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

    final maps = await db.query(
      'pomodoro_sessions',
      where: 'start_time BETWEEN ? AND ?',
      whereArgs: [
        startOfDay.millisecondsSinceEpoch,
        endOfDay.millisecondsSinceEpoch,
      ],
      orderBy: 'start_time DESC',
    );
    return maps.map((map) => _mapToSession(map)).toList();
  }

  Future<int> getTotalSessionsByTask(String taskId) async {
    final db = await databaseHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM pomodoro_sessions WHERE task_id = ? AND completed = 1',
      [taskId],
    );
    return (result.first['count'] as int?) ?? 0;
  }

  Future<int> getTotalFocusMinutes(DateTime startDate, DateTime endDate) async {
    final db = await databaseHelper.database;
    final result = await db.rawQuery(
      'SELECT SUM(duration) as total FROM pomodoro_sessions WHERE completed = 1 AND start_time BETWEEN ? AND ?',
      [startDate.millisecondsSinceEpoch, endDate.millisecondsSinceEpoch],
    );
    final total = (result.first['total'] as int?) ?? 0;
    return total ~/ 60; // konversi ke menit
  }

  PomodoroSession _mapToSession(Map<String, dynamic> map) {
    return PomodoroSession(
      id: map['id'] as String,
      taskId: map['task_id'] as String?,
      startTime: DateTime.fromMillisecondsSinceEpoch(map['start_time'] as int),
      endTime: map['end_time'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['end_time'] as int)
          : null,
      duration: map['duration'] as int,
      completed: (map['completed'] as int) == 1,
    );
  }
}
