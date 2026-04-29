import 'package:sqflite/sqflite.dart';
import '../../domain/entities/task.dart';

class SubTaskDao {
  final Database _database;

  SubTaskDao(this._database);

  /// Get all sub-tasks for a parent task
  Future<List<Task>> getSubTasks(String parentId) async {
    final result = await _database.query(
      'tasks',
      where: 'parent_id = ?',
      whereArgs: [parentId],
      orderBy: 'created_at ASC',
    );

    return result.map((map) {
      return Task(
        id: map['id'] as String,
        title: map['title'] as String,
        description: map['description'] as String?,
        priority: map['priority'] as int,
        urgency: map['urgency'] as int,
        importance: map['importance'] as int,
        status: map['status'] as String,
        dueDate: map['due_date'] != null
            ? DateTime.fromMillisecondsSinceEpoch(map['due_date'] as int)
            : null,
        categoryId: map['category_id'] as String?,
        parentId: map['parent_id'] as String?,
        createdAt: DateTime.fromMillisecondsSinceEpoch(
          map['created_at'] as int,
        ),
        updatedAt: DateTime.fromMillisecondsSinceEpoch(
          map['updated_at'] as int,
        ),
      );
    }).toList();
  }

  /// Get count of completed sub-tasks for a parent task
  Future<int> getCompletedSubTaskCount(String parentId) async {
    final result = await _database.rawQuery(
      'SELECT COUNT(*) as count FROM tasks WHERE parent_id = ? AND status = ?',
      [parentId, 'done'],
    );
    return (result.first['count'] as int?) ?? 0;
  }

  /// Get total sub-task count for a parent task
  Future<int> getSubTaskCount(String parentId) async {
    final result = await _database.rawQuery(
      'SELECT COUNT(*) as count FROM tasks WHERE parent_id = ?',
      [parentId],
    );
    return (result.first['count'] as int?) ?? 0;
  }

  /// Get parent task ID if this task is a sub-task
  Future<String?> getParentTaskId(String taskId) async {
    final result = await _database.query(
      'tasks',
      columns: ['parent_id'],
      where: 'id = ?',
      whereArgs: [taskId],
    );

    if (result.isEmpty) return null;
    return result.first['parent_id'] as String?;
  }

  /// Get root parent task (follow the chain if nested)
  Future<String?> getRootParentTaskId(String taskId) async {
    var currentId = taskId;
    var parentId = await getParentTaskId(currentId);

    while (parentId != null) {
      currentId = parentId;
      parentId = await getParentTaskId(currentId);
    }

    return currentId == taskId ? null : currentId;
  }

  /// Check if a task has any sub-tasks
  Future<bool> hasSubTasks(String taskId) async {
    final result = await _database.rawQuery(
      'SELECT COUNT(*) as count FROM tasks WHERE parent_id = ?',
      [taskId],
    );
    return ((result.first['count'] as int?) ?? 0) > 0;
  }

  /// Get all descendant tasks (including sub-sub-tasks)
  Future<List<Task>> getAllDescendants(String parentId) async {
    final result = await _database.rawQuery(
      '''
      WITH RECURSIVE descendants AS (
        SELECT * FROM tasks WHERE parent_id = ?
        UNION ALL
        SELECT t.* FROM tasks t
        JOIN descendants d ON t.parent_id = d.id
      )
      SELECT * FROM descendants ORDER BY created_at ASC
    ''',
      [parentId],
    );

    return result.map((map) {
      return Task(
        id: map['id'] as String,
        title: map['title'] as String,
        description: map['description'] as String?,
        priority: map['priority'] as int,
        urgency: map['urgency'] as int,
        importance: map['importance'] as int,
        status: map['status'] as String,
        dueDate: map['due_date'] != null
            ? DateTime.fromMillisecondsSinceEpoch(map['due_date'] as int)
            : null,
        categoryId: map['category_id'] as String?,
        parentId: map['parent_id'] as String?,
        createdAt: DateTime.fromMillisecondsSinceEpoch(
          map['created_at'] as int,
        ),
        updatedAt: DateTime.fromMillisecondsSinceEpoch(
          map['updated_at'] as int,
        ),
      );
    }).toList();
  }

  /// Delete task and all its sub-tasks recursively
  Future<void> deleteTaskAndSubTasks(String taskId) async {
    // Get all sub-tasks recursively
    final descendants = await getAllDescendants(taskId);

    // Delete all descendants first
    for (final task in descendants) {
      await _database.delete('tasks', where: 'id = ?', whereArgs: [task.id]);
    }

    // Delete the main task
    await _database.delete('tasks', where: 'id = ?', whereArgs: [taskId]);
  }

  /// Update parent task status based on sub-task completion
  /// Parent is 'done' only if all sub-tasks are 'done'
  Future<void> updateParentTaskStatus(String parentId) async {
    final subTasks = await getSubTasks(parentId);

    if (subTasks.isEmpty) return;

    final allDone = subTasks.every((task) => task.status == 'done');
    final newStatus = allDone ? 'done' : 'in_progress';

    await _database.update(
      'tasks',
      {
        'status': newStatus,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [parentId],
    );
  }
}
