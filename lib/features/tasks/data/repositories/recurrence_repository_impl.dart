import 'package:uuid/uuid.dart';
import '../../data/dao/recurrence_rule_dao.dart';
import '../../data/dao/task_dao.dart';
import '../../domain/entities/recurrence_rule.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/recurrence_repository.dart';

class RecurrenceRepositoryImpl implements RecurrenceRepository {
  final RecurrenceRuleDao _recurrenceRuleDao;
  final TaskDao _taskDao;

  RecurrenceRepositoryImpl({
    required RecurrenceRuleDao recurrenceRuleDao,
    required TaskDao taskDao,
  }) : _recurrenceRuleDao = recurrenceRuleDao,
       _taskDao = taskDao;

  @override
  Future<RecurrenceRule?> getByTaskId(String taskId) async {
    return await _recurrenceRuleDao.getByTaskId(taskId);
  }

  @override
  Future<List<RecurrenceRule>> getAll() async {
    return await _recurrenceRuleDao.getAll();
  }

  @override
  Future<List<RecurrenceRule>> getActive() async {
    return await _recurrenceRuleDao.getActive();
  }

  @override
  Future<void> createRecurrenceRule(RecurrenceRule rule) async {
    await _recurrenceRuleDao.insert(rule);
  }

  @override
  Future<void> updateRecurrenceRule(RecurrenceRule rule) async {
    await _recurrenceRuleDao.update(rule);
  }

  @override
  Future<void> deleteRecurrenceRule(String id) async {
    await _recurrenceRuleDao.delete(id);
  }

  @override
  Future<void> deleteByTaskId(String taskId) async {
    await _recurrenceRuleDao.deleteByTaskId(taskId);
  }

  @override
  Future<String?> generateNextOccurrence(String taskId) async {
    // Get the original task
    final originalTask = await _taskDao.getById(taskId);
    if (originalTask == null) return null;

    // Get recurrence rule
    final recurrenceRule = await _recurrenceRuleDao.getByTaskId(taskId);
    if (recurrenceRule == null) return null;

    // Check if we've reached max occurrences
    if (recurrenceRule.maxOccurrences != null) {
      final childTasks = await _taskDao.getChildTasks(taskId);
      if (childTasks.length >= recurrenceRule.maxOccurrences!) {
        return null;
      }
    }

    // Calculate next due date
    DateTime nextDueDate;
    if (originalTask.dueDate == null) {
      nextDueDate = DateTime.now();
    } else {
      nextDueDate = _calculateNextDate(
        originalTask.dueDate!,
        recurrenceRule.frequency,
        recurrenceRule.interval,
        recurrenceRule.daysOfWeek,
      );
    }

    // Check if we've passed the end date
    if (recurrenceRule.endDate != null &&
        nextDueDate.isAfter(recurrenceRule.endDate!)) {
      return null;
    }

    // Create new task instance
    final newTask = Task(
      id: const Uuid().v4(),
      title: originalTask.title,
      description: originalTask.description,
      priority: originalTask.priority,
      urgency: originalTask.urgency,
      importance: originalTask.importance,
      status: 'todo',
      dueDate: nextDueDate,
      categoryId: originalTask.categoryId,
      parentId: taskId,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    // Save new task
    await _taskDao.insert(newTask);

    return newTask.id;
  }

  /// Calculate next date based on recurrence frequency
  DateTime _calculateNextDate(
    DateTime currentDate,
    RecurrenceFrequency frequency,
    int interval,
    List<int> daysOfWeek,
  ) {
    switch (frequency) {
      case RecurrenceFrequency.daily:
        return currentDate.add(Duration(days: interval));

      case RecurrenceFrequency.weekly:
        if (daysOfWeek.isEmpty) {
          // If no specific days, just add a week
          return currentDate.add(Duration(days: 7 * interval));
        } else {
          // Find next occurrence on specified days
          var nextDate = currentDate.add(const Duration(days: 1));
          while (!daysOfWeek.contains(nextDate.weekday % 7)) {
            nextDate = nextDate.add(const Duration(days: 1));
          }
          return nextDate;
        }

      case RecurrenceFrequency.biweekly:
        return currentDate.add(Duration(days: 14 * interval));

      case RecurrenceFrequency.monthly:
        var nextDate = DateTime(
          currentDate.year,
          currentDate.month + interval,
          currentDate.day,
        );
        // Handle case where day doesn't exist in next month
        while (nextDate.day != currentDate.day) {
          nextDate = nextDate.subtract(const Duration(days: 1));
        }
        return nextDate;

      case RecurrenceFrequency.yearly:
        return DateTime(
          currentDate.year + interval,
          currentDate.month,
          currentDate.day,
        );
    }
  }
}

/// Extension to TaskDao to get child tasks
extension on TaskDao {
  Future<List<Task>> getChildTasks(String parentId) async {
    // This would need to be added to TaskDao
    // For now, returning empty list - this will need proper implementation
    return [];
  }
}
