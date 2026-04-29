import '../../domain/repositories/task_repository.dart';

class CompleteTask {
  final TaskRepository repository;

  CompleteTask(this.repository);

  Future<void> call(String id) async {
    return await repository.completeTask(id);
  }
}
