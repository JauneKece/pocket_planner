import '../../domain/entities/time_block.dart';
import '../../../../core/database/database_helper.dart';

class TimeBlockDao {
  final DatabaseHelper databaseHelper;

  TimeBlockDao(this.databaseHelper);

  Future<List<TimeBlock>> getAllTimeBlocks() async {
    final db = await databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('time_blocks');
    return List.generate(maps.length, (i) => _mapToTimeBlock(maps[i]));
  }

  Future<List<TimeBlock>> getTimeBlocksByDate(DateTime date) async {
    final db = await databaseHelper.database;
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final List<Map<String, dynamic>> maps = await db.query(
      'time_blocks',
      where: 'start_time >= ? AND start_time < ?',
      whereArgs: [
        startOfDay.millisecondsSinceEpoch,
        endOfDay.millisecondsSinceEpoch,
      ],
      orderBy: 'start_time ASC',
    );
    return List.generate(maps.length, (i) => _mapToTimeBlock(maps[i]));
  }

  Future<TimeBlock?> getTimeBlockById(String id) async {
    final db = await databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'time_blocks',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return _mapToTimeBlock(maps.first);
  }

  Future<void> insertTimeBlock(TimeBlock block) async {
    final db = await databaseHelper.database;
    await db.insert('time_blocks', _timeBlockToMap(block));
  }

  Future<void> updateTimeBlock(TimeBlock block) async {
    final db = await databaseHelper.database;
    await db.update(
      'time_blocks',
      _timeBlockToMap(block),
      where: 'id = ?',
      whereArgs: [block.id],
    );
  }

  Future<void> deleteTimeBlock(String id) async {
    final db = await databaseHelper.database;
    await db.delete('time_blocks', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<TimeBlock>> getConflictingBlocks(TimeBlock block) async {
    final db = await databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'time_blocks',
      where: 'id != ? AND start_time < ? AND end_time > ?',
      whereArgs: [
        block.id,
        block.endTime.millisecondsSinceEpoch,
        block.startTime.millisecondsSinceEpoch,
      ],
    );
    return List.generate(maps.length, (i) => _mapToTimeBlock(maps[i]));
  }

  TimeBlock _mapToTimeBlock(Map<String, dynamic> map) {
    return TimeBlock(
      id: map['id'],
      title: map['title'],
      startTime: DateTime.fromMillisecondsSinceEpoch(map['start_time']),
      endTime: DateTime.fromMillisecondsSinceEpoch(map['end_time']),
      color: map['color'],
      taskId: map['task_id'],
      note: map['note'],
    );
  }

  Map<String, dynamic> _timeBlockToMap(TimeBlock block) {
    return {
      'id': block.id,
      'title': block.title,
      'start_time': block.startTime.millisecondsSinceEpoch,
      'end_time': block.endTime.millisecondsSinceEpoch,
      'color': block.color,
      'task_id': block.taskId,
      'note': block.note,
    };
  }
}
