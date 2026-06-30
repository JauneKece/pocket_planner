import '../entities/daily_schedule_item.dart';

abstract class DailyScheduleRepository {
  Future<List<DailyScheduleItem>> getDailySchedule(String scheduledDate);
  Future<DailyScheduleItem?> getScheduleItemById(String id);
  Future<List<DailyScheduleItem>> getScheduleItemsByTaskId(String taskId);
  Future<void> addTaskToSchedule(DailyScheduleItem item);
  Future<void> updateScheduleItem(DailyScheduleItem item);
  Future<void> removeFromSchedule(String scheduleItemId);
  Future<void> markScheduleItemComplete(String scheduleItemId, bool completed);
  Future<List<ScheduleConflict>> checkConflictsWithTimeBlocks(
    String scheduledDate,
    String startTime,
    String endTime,
  );
  Future<void> deleteScheduleItemsByDate(String scheduledDate);
}
