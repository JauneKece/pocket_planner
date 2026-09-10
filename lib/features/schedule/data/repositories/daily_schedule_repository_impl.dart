import 'package:intl/intl.dart';
import '../dao/daily_schedule_dao.dart';
import '../../domain/entities/daily_schedule_item.dart';
import '../../domain/repositories/daily_schedule_repository.dart';
import '../../../calendar/domain/repositories/time_block_repository.dart';

class DailyScheduleRepositoryImpl implements DailyScheduleRepository {
  final DailyScheduleDao dailyScheduleDao;
  final TimeBlockRepository timeBlockRepository;

  DailyScheduleRepositoryImpl({
    required this.dailyScheduleDao,
    required this.timeBlockRepository,
  });

  @override
  Future<List<DailyScheduleItem>> getDailySchedule(String scheduledDate) async {
    return await dailyScheduleDao.getDailySchedule(scheduledDate);
  }

  @override
  Future<DailyScheduleItem?> getScheduleItemById(String id) async {
    return await dailyScheduleDao.getScheduleItemById(id);
  }

  @override
  Future<List<DailyScheduleItem>> getScheduleItemsByTaskId(
    String taskId,
  ) async {
    return await dailyScheduleDao.getScheduleItemsByTaskId(taskId);
  }

  @override
  Future<void> addTaskToSchedule(DailyScheduleItem item) async {
    await dailyScheduleDao.insertScheduleItem(item);
  }

  @override
  Future<void> updateScheduleItem(DailyScheduleItem item) async {
    await dailyScheduleDao.updateScheduleItem(item);
  }

  @override
  Future<void> removeFromSchedule(String scheduleItemId) async {
    await dailyScheduleDao.deleteScheduleItem(scheduleItemId);
  }

  @override
  Future<void> markScheduleItemComplete(
    String scheduleItemId,
    bool completed,
  ) async {
    await dailyScheduleDao.markScheduleItemComplete(scheduleItemId, completed);
  }

  @override
  Future<List<ScheduleConflict>> checkConflictsWithTimeBlocks(
    String scheduledDate,
    String startTime,
    String endTime,
  ) async {
    try {
      final conflicts = <ScheduleConflict>[];

      // Parse scheduledDate and times
      final dateFormat = DateFormat('yyyy-MM-dd');
      final timeFormat = DateFormat('HH:mm');

      final date = dateFormat.parse(scheduledDate);
      final scheduleStart = timeFormat.parse(startTime);
      final scheduleEnd = timeFormat.parse(endTime);

      // Create DateTime objects for comparison
      final scheduleStartDt = DateTime(
        date.year,
        date.month,
        date.day,
        scheduleStart.hour,
        scheduleStart.minute,
      );
      final scheduleEndDt = DateTime(
        date.year,
        date.month,
        date.day,
        scheduleEnd.hour,
        scheduleEnd.minute,
      );

      // Check for overlaps with existing daily schedule items
      final existingScheduleItems = await dailyScheduleDao.getDailySchedule(scheduledDate);
      for (final existing in existingScheduleItems) {
        final existingStart = timeFormat.parse(existing.startTime);
        final existingEnd = timeFormat.parse(existing.endTime);

        final existingStartDt = DateTime(
          date.year,
          date.month,
          date.day,
          existingStart.hour,
          existingStart.minute,
        );
        final existingEndDt = DateTime(
          date.year,
          date.month,
          date.day,
          existingEnd.hour,
          existingEnd.minute,
        );

        if (_timeRangesOverlap(
          scheduleStartDt,
          scheduleEndDt,
          existingStartDt,
          existingEndDt,
        )) {
          conflicts.add(
            ScheduleConflict(
              id: '${existing.id}_conflict',
              scheduleItemId: existing.id,
              timeBlockId: '',
              conflictType: 'overlap',
              createdAt: DateTime.now(),
            ),
          );
        }
      }

      // Get all time blocks for that day
      final timeBlocks = await timeBlockRepository.getTimeBlocksByDate(date);

      // Check for overlaps
      for (final timeBlock in timeBlocks) {
        // Check if TimeBlock overlaps with this schedule
        if (_timeRangesOverlap(
          scheduleStartDt,
          scheduleEndDt,
          timeBlock.startTime,
          timeBlock.endTime,
        )) {
          conflicts.add(
            ScheduleConflict(
              id: '${timeBlock.id}_conflict',
              scheduleItemId: '', // Will be filled when saving
              timeBlockId: timeBlock.id,
              conflictType: 'overlap',
              createdAt: DateTime.now(),
            ),
          );
        } else if (_isAdjacentOrClose(scheduleEndDt, timeBlock.startTime)) {
          conflicts.add(
            ScheduleConflict(
              id: '${timeBlock.id}_adjacent',
              scheduleItemId: '', // Will be filled when saving
              timeBlockId: timeBlock.id,
              conflictType: 'adjacent',
              createdAt: DateTime.now(),
            ),
          );
        }
      }

      return conflicts;
    } catch (e) {
      throw Exception('Failed to check conflicts: $e');
    }
  }

  @override
  Future<void> deleteScheduleItemsByDate(String scheduledDate) async {
    await dailyScheduleDao.deleteScheduleItemsByDate(scheduledDate);
  }

  bool _timeRangesOverlap(
    DateTime start1,
    DateTime end1,
    DateTime start2,
    DateTime end2,
  ) {
    return start1.isBefore(end2) && end1.isAfter(start2);
  }

  bool _isAdjacentOrClose(DateTime taskEnd, DateTime blockEnd) {
    // Check if they're within 5 minutes of each other
    final difference = blockEnd.difference(taskEnd).inMinutes.abs();
    return difference < 5;
  }
}
