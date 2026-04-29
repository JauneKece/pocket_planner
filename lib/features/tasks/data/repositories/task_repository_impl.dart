import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../dao/task_dao.dart';

class TaskRepositoryImpl implements TaskRepository {
  final TaskDao taskDao;

  TaskRepositoryImpl(this.taskDao);

  @override
  Future<List<Task>> getTasks() => taskDao.getAllTasks();

  @override
  Future<List<Task>> getTasksByStatus(String status) =>
      taskDao.getTasksByStatus(status);

  @override
  Future<Task?> getTaskById(String id) => taskDao.getTaskById(id);

  @override
  Future<void> createTask(Task task) => taskDao.insertTask(task);

  @override
  Future<void> updateTask(Task task) => taskDao.updateTask(task);

  @override
  Future<void> deleteTask(String id) => taskDao.deleteTask(id);

  @override
  Future<void> completeTask(String id) => taskDao.completeTask(id);

  @override
  Future<List<Task>> getTasksByCategory(String categoryId) =>
      taskDao.getTasksByCategory(categoryId);

  @override
  Future<List<Task>> getTasksByDueDate(DateTime date) =>
      taskDao.getTasksByDueDate(date);

  @override
  Future<List<Task>> getSubTasks(String parentTaskId) =>
      taskDao.getSubTasks(parentTaskId);
}
