import 'package:sqflite/sqflite.dart';
import '../../domain/entities/recurrence_rule.dart';

class RecurrenceRuleDao {
  final Database _database;

  RecurrenceRuleDao(this._database);

  /// Convert RecurrenceFrequency enum to string for storage
  String _frequencyToString(RecurrenceFrequency frequency) {
    return frequency.toString().split('.').last;
  }

  /// Convert string to RecurrenceFrequency enum
  RecurrenceFrequency _stringToFrequency(String value) {
    return RecurrenceFrequency.values.firstWhere(
      (e) => e.toString().split('.').last == value,
    );
  }

  /// Convert RecurrenceRule to JSON map for database storage
  Map<String, dynamic> _toMap(RecurrenceRule rule) {
    return {
      'id': rule.id,
      'task_id': rule.taskId,
      'frequency': _frequencyToString(rule.frequency),
      'interval': rule.interval,
      'end_date': rule.endDate?.millisecondsSinceEpoch,
      'max_occurrences': rule.maxOccurrences,
      'days_of_week': rule.daysOfWeek.join(','),
      'created_at': rule.createdAt.millisecondsSinceEpoch,
      'updated_at': rule.updatedAt.millisecondsSinceEpoch,
    };
  }

  /// Convert database map to RecurrenceRule
  RecurrenceRule _fromMap(Map<String, dynamic> map) {
    final daysOfWeekStr = map['days_of_week'] as String?;
    final daysOfWeek = daysOfWeekStr != null && daysOfWeekStr.isNotEmpty
        ? daysOfWeekStr.split(',').map((e) => int.parse(e)).toList()
        : <int>[];

    return RecurrenceRule(
      id: map['id'],
      taskId: map['task_id'],
      frequency: _stringToFrequency(map['frequency']),
      interval: map['interval'],
      endDate: map['end_date'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['end_date'])
          : null,
      maxOccurrences: map['max_occurrences'],
      daysOfWeek: daysOfWeek,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at']),
    );
  }

  /// Get recurrence rule by task ID
  Future<RecurrenceRule?> getByTaskId(String taskId) async {
    final result = await _database.query(
      'recurrence_rules',
      where: 'task_id = ?',
      whereArgs: [taskId],
    );

    if (result.isEmpty) return null;
    return _fromMap(result.first);
  }

  /// Get all recurrence rules
  Future<List<RecurrenceRule>> getAll() async {
    final result = await _database.query('recurrence_rules');
    return result.map((map) => _fromMap(map)).toList();
  }

  /// Get active recurrence rules (not ended, not max occurrences reached)
  Future<List<RecurrenceRule>> getActive() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final result = await _database.query(
      'recurrence_rules',
      where: 'end_date IS NULL OR end_date > ?',
      whereArgs: [now],
    );
    return result.map((map) => _fromMap(map)).toList();
  }

  /// Insert a new recurrence rule
  Future<void> insert(RecurrenceRule rule) async {
    await _database.insert(
      'recurrence_rules',
      _toMap(rule),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Update recurrence rule
  Future<void> update(RecurrenceRule rule) async {
    await _database.update(
      'recurrence_rules',
      _toMap(rule),
      where: 'id = ?',
      whereArgs: [rule.id],
    );
  }

  /// Delete recurrence rule
  Future<void> delete(String id) async {
    await _database.delete(
      'recurrence_rules',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Delete recurrence rule by task ID
  Future<void> deleteByTaskId(String taskId) async {
    await _database.delete(
      'recurrence_rules',
      where: 'task_id = ?',
      whereArgs: [taskId],
    );
  }
}
