import 'package:sqflite/sqflite.dart';
import '../../domain/entities/daily_schedule_item.dart';

class DailyScheduleDao {
  final Database database;

  DailyScheduleDao(this.database);

  Future<List<DailyScheduleItem>> getDailySchedule(String scheduledDate) async {
    try {
      final results = await database.query(
        'daily_schedule_items',
        where: 'scheduled_date = ?',
        whereArgs: [scheduledDate],
        orderBy: 'start_time ASC',
      );

      return results.map((map) => _mapToScheduleItem(map)).toList();
    } catch (e) {
      throw Exception('Failed to get daily schedule: $e');
    }
  }

  Future<DailyScheduleItem?> getScheduleItemById(String id) async {
    try {
      final results = await database.query(
        'daily_schedule_items',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (results.isEmpty) return null;
      return _mapToScheduleItem(results.first);
    } catch (e) {
      throw Exception('Failed to get schedule item: $e');
    }
  }

  Future<List<DailyScheduleItem>> getScheduleItemsByTaskId(
    String taskId,
  ) async {
    try {
      final results = await database.query(
        'daily_schedule_items',
        where: 'task_id = ?',
        whereArgs: [taskId],
        orderBy: 'scheduled_date DESC, start_time ASC',
      );

      return results.map((map) => _mapToScheduleItem(map)).toList();
    } catch (e) {
      throw Exception('Failed to get schedule items by task: $e');
    }
  }

  Future<void> insertScheduleItem(DailyScheduleItem item) async {
    try {
      await database.insert('daily_schedule_items', {
        'id': item.id,
        'task_id': item.taskId,
        'scheduled_date': item.scheduledDate,
        'start_time': item.startTime,
        'end_time': item.endTime,
        'notes': item.notes,
        'completed': item.completed ? 1 : 0,
        'created_at': item.createdAt.millisecondsSinceEpoch,
        'updated_at': item.updatedAt.millisecondsSinceEpoch,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    } catch (e) {
      throw Exception('Failed to insert schedule item: $e');
    }
  }

  Future<void> updateScheduleItem(DailyScheduleItem item) async {
    try {
      await database.update(
        'daily_schedule_items',
        {
          'task_id': item.taskId,
          'scheduled_date': item.scheduledDate,
          'start_time': item.startTime,
          'end_time': item.endTime,
          'notes': item.notes,
          'completed': item.completed ? 1 : 0,
          'updated_at': DateTime.now().millisecondsSinceEpoch,
        },
        where: 'id = ?',
        whereArgs: [item.id],
      );
    } catch (e) {
      throw Exception('Failed to update schedule item: $e');
    }
  }

  Future<void> deleteScheduleItem(String id) async {
    try {
      await database.delete(
        'daily_schedule_items',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw Exception('Failed to delete schedule item: $e');
    }
  }

  Future<void> markScheduleItemComplete(String id, bool completed) async {
    try {
      await database.update(
        'daily_schedule_items',
        {
          'completed': completed ? 1 : 0,
          'updated_at': DateTime.now().millisecondsSinceEpoch,
        },
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw Exception('Failed to mark schedule item complete: $e');
    }
  }

  Future<void> deleteScheduleItemsByDate(String scheduledDate) async {
    try {
      await database.delete(
        'daily_schedule_items',
        where: 'scheduled_date = ?',
        whereArgs: [scheduledDate],
      );
    } catch (e) {
      throw Exception('Failed to delete schedule items by date: $e');
    }
  }

  DailyScheduleItem _mapToScheduleItem(Map<String, dynamic> map) {
    return DailyScheduleItem(
      id: map['id'] as String,
      taskId: map['task_id'] as String,
      scheduledDate: map['scheduled_date'] as String,
      startTime: map['start_time'] as String,
      endTime: map['end_time'] as String,
      notes: map['notes'] as String?,
      completed: (map['completed'] as int) == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
    );
  }
}
