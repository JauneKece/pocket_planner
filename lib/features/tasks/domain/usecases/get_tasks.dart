import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';

class GetTasks {
  final TaskRepository repository;

  GetTasks(this.repository);

  Future<List<Task>> call() async {
    return await repository.getTasks();
  }
}

class GetTasksByStatus {
  final TaskRepository repository;

  GetTasksByStatus(this.repository);

  Future<List<Task>> call(String status) async {
    return await repository.getTasksByStatus(status);
  }
}

class GetTaskById {
  final TaskRepository repository;

  GetTaskById(this.repository);

  Future<Task?> call(String id) async {
    return await repository.getTaskById(id);
  }
}
