import '../entities/recurrence_rule.dart';

abstract class RecurrenceRepository {
  /// Get recurrence rule by task ID
  Future<RecurrenceRule?> getByTaskId(String taskId);

  /// Get all recurrence rules
  Future<List<RecurrenceRule>> getAll();

  /// Get active recurrence rules
  Future<List<RecurrenceRule>> getActive();

  /// Create a recurrence rule
  Future<void> createRecurrenceRule(RecurrenceRule rule);

  /// Update a recurrence rule
  Future<void> updateRecurrenceRule(RecurrenceRule rule);

  /// Delete a recurrence rule
  Future<void> deleteRecurrenceRule(String id);

  /// Delete recurrence rule by task ID
  Future<void> deleteByTaskId(String taskId);

  /// Generate next occurrence of a recurring task
  /// Returns the new task ID if created, null if no more occurrences
  Future<String?> generateNextOccurrence(String taskId);
}
