import '../../domain/entities/habit.dart';
import '../../../../core/database/database_helper.dart';

class HabitDao {
  final DatabaseHelper databaseHelper;

  HabitDao(this.databaseHelper);

  Future<List<Habit>> getAllHabits() async {
    final db = await databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'habits',
      orderBy: 'created_at DESC',
    );
    return List.generate(maps.length, (i) => _mapToHabit(maps[i]));
  }

  Future<List<Habit>> getActiveHabits() async {
    final db = await databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'habits',
      where: 'active = ?',
      whereArgs: [1],
      orderBy: 'created_at DESC',
    );
    return List.generate(maps.length, (i) => _mapToHabit(maps[i]));
  }

  Future<Habit?> getHabitById(String id) async {
    final db = await databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'habits',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return _mapToHabit(maps.first);
  }

  Future<void> insertHabit(Habit habit) async {
    final db = await databaseHelper.database;
    await db.insert('habits', _habitToMap(habit));
  }

  Future<void> updateHabit(Habit habit) async {
    final db = await databaseHelper.database;
    await db.update(
      'habits',
      _habitToMap(habit),
      where: 'id = ?',
      whereArgs: [habit.id],
    );
  }

  Future<void> deleteHabit(String id) async {
    final db = await databaseHelper.database;
    // Delete all logs first (due to foreign key)
    await db.delete('habit_logs', where: 'habit_id = ?', whereArgs: [id]);
    // Then delete the habit
    await db.delete('habits', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> toggleHabitActive(String id, bool active) async {
    final db = await databaseHelper.database;
    await db.update(
      'habits',
      {'active': active ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Habit _mapToHabit(Map<String, dynamic> map) {
    return Habit(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      frequency: map['frequency'],
      target: map['target'],
      color: map['color'],
      icon: map['icon'],
      active: map['active'] == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']),
      reminderTime: map['reminder_time'] as String?,
    );
  }

  Map<String, dynamic> _habitToMap(Habit habit) {
    return {
      'id': habit.id,
      'name': habit.name,
      'description': habit.description,
      'frequency': habit.frequency,
      'target': habit.target,
      'color': habit.color,
      'icon': habit.icon,
      'active': habit.active ? 1 : 0,
      'created_at': habit.createdAt.millisecondsSinceEpoch,
      'reminder_time': habit.reminderTime,
    };
  }
}
