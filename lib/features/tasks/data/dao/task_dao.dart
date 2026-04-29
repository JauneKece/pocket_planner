import '../../domain/entities/task.dart';
import '../../../../core/database/database_helper.dart';

class TaskDao {
  final DatabaseHelper databaseHelper;

  TaskDao(this.databaseHelper);

  Future<List<Task>> getAllTasks() async {
    final db = await databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('tasks');
    return List.generate(maps.length, (i) => _mapToTask(maps[i]));
  }

  Future<List<Task>> getTasksByStatus(String status) async {
    final db = await databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tasks',
      where: 'status = ?',
      whereArgs: [status],
    );
    return List.generate(maps.length, (i) => _mapToTask(maps[i]));
  }

  Future<Task?> getTaskById(String id) async {
    final db = await databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return _mapToTask(maps.first);
  }

  Future<void> insertTask(Task task) async {
    final db = await databaseHelper.database;
    await db.insert('tasks', _taskToMap(task));
  }

  Future<void> updateTask(Task task) async {
    final db = await databaseHelper.database;
    await db.update(
      'tasks',
      _taskToMap(task),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<void> deleteTask(String id) async {
    final db = await databaseHelper.database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> completeTask(String id) async {
    final db = await databaseHelper.database;
    await db.update(
      'tasks',
      {'status': 'done', 'updated_at': DateTime.now().millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Task>> getTasksByCategory(String categoryId) async {
    final db = await databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tasks',
      where: 'category_id = ?',
      whereArgs: [categoryId],
    );
    return List.generate(maps.length, (i) => _mapToTask(maps[i]));
  }

  Future<List<Task>> getTasksByDueDate(DateTime date) async {
    final db = await databaseHelper.database;
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final List<Map<String, dynamic>> maps = await db.query(
      'tasks',
      where: 'due_date >= ? AND due_date < ?',
      whereArgs: [
        startOfDay.millisecondsSinceEpoch,
        endOfDay.millisecondsSinceEpoch,
      ],
    );
    return List.generate(maps.length, (i) => _mapToTask(maps[i]));
  }

  /// Get all sub-tasks for a parent task
  Future<List<Task>> getSubTasks(String parentId) async {
    final db = await databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tasks',
      where: 'parent_id = ?',
      whereArgs: [parentId],
      orderBy: 'created_at ASC',
    );
    return List.generate(maps.length, (i) => _mapToTask(maps[i]));
  }

  /// Get child tasks (alias for getSubTasks)
  Future<List<Task>> getChildTasks(String parentId) async {
    return await getSubTasks(parentId);
  }

  /// Check if a task has any sub-tasks
  Future<bool> hasSubTasks(String taskId) async {
    final db = await databaseHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM tasks WHERE parent_id = ?',
      [taskId],
    );
    return ((result.first['count'] as int?) ?? 0) > 0;
  }

  /// Generic insert method
  Future<void> insert(Task task) async {
    return await insertTask(task);
  }

  /// Generic getById method
  Future<Task?> getById(String id) async {
    return await getTaskById(id);
  }

  Task _mapToTask(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      priority: map['priority'],
      urgency: map['urgency'],
      importance: map['importance'],
      status: map['status'],
      dueDate: map['due_date'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['due_date'])
          : null,
      categoryId: map['category_id'],
      parentId: map['parent_id'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at']),
    );
  }

  Map<String, dynamic> _taskToMap(Task task) {
    return {
      'id': task.id,
      'title': task.title,
      'description': task.description,
      'priority': task.priority,
      'urgency': task.urgency,
      'importance': task.importance,
      'status': task.status,
      'due_date': task.dueDate?.millisecondsSinceEpoch,
      'category_id': task.categoryId,
      'parent_id': task.parentId,
      'created_at': task.createdAt.millisecondsSinceEpoch,
      'updated_at': task.updatedAt.millisecondsSinceEpoch,
    };
  }
}
