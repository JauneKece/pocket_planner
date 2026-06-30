import '../entities/daily_schedule_item.dart';
import '../repositories/daily_schedule_repository.dart';

class GetDailySchedule {
  final DailyScheduleRepository repository;

  GetDailySchedule(this.repository);

  Future<List<DailyScheduleItem>> call(String scheduledDate) async {
    return await repository.getDailySchedule(scheduledDate);
  }
}

class AddTaskToSchedule {
  final DailyScheduleRepository repository;

  AddTaskToSchedule(this.repository);

  Future<void> call(DailyScheduleItem item) async {
    await repository.addTaskToSchedule(item);
  }
}

class RemoveFromSchedule {
  final DailyScheduleRepository repository;

  RemoveFromSchedule(this.repository);

  Future<void> call(String scheduleItemId) async {
    await repository.removeFromSchedule(scheduleItemId);
  }
}

class MarkScheduleComplete {
  final DailyScheduleRepository repository;

  MarkScheduleComplete(this.repository);

  Future<void> call(String scheduleItemId, bool completed) async {
    await repository.markScheduleItemComplete(scheduleItemId, completed);
  }
}

class CheckScheduleConflicts {
  final DailyScheduleRepository repository;

  CheckScheduleConflicts(this.repository);

  Future<List<ScheduleConflict>> call(
    String scheduledDate,
    String startTime,
    String endTime,
  ) async {
    return await repository.checkConflictsWithTimeBlocks(
      scheduledDate,
      startTime,
      endTime,
    );
  }
}
