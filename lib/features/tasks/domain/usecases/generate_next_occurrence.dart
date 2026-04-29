import '../repositories/recurrence_repository.dart';

class GenerateNextOccurrenceUseCase {
  final RecurrenceRepository repository;

  GenerateNextOccurrenceUseCase(this.repository);

  /// Generate next occurrence of a recurring task
  /// Returns the new task ID if created, null if no more occurrences
  Future<String?> call(String taskId) async {
    return await repository.generateNextOccurrence(taskId);
  }
}
