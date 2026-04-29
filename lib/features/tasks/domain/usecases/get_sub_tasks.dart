import '../entities/task.dart';
import '../repositories/task_repository.dart';

class GetSubTasksUseCase {
  final TaskRepository repository;

  GetSubTasksUseCase(this.repository);

  /// Get all sub-tasks for a parent task
  Future<List<Task>> call(String parentTaskId) async {
    return await repository.getSubTasks(parentTaskId);
  }
}
