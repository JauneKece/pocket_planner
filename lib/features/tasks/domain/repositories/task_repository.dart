import '../entities/task.dart';

abstract class TaskRepository {
  Future<List<Task>> getTasks();
  Future<List<Task>> getTasksByStatus(String status);
  Future<Task?> getTaskById(String id);
  Future<void> createTask(Task task);
  Future<void> updateTask(Task task);
  Future<void> deleteTask(String id);
  Future<void> completeTask(String id);
  Future<List<Task>> getTasksByCategory(String categoryId);
  Future<List<Task>> getTasksByDueDate(DateTime date);
  Future<List<Task>> getSubTasks(String parentTaskId);
}
