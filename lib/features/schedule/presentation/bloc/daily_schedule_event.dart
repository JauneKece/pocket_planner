import 'package:equatable/equatable.dart';
import '../../domain/entities/daily_schedule_item.dart';

abstract class DailyScheduleEvent extends Equatable {
  const DailyScheduleEvent();

  @override
  List<Object?> get props => [];
}

class LoadDailyScheduleEvent extends DailyScheduleEvent {
  final String scheduledDate;

  const LoadDailyScheduleEvent(this.scheduledDate);

  @override
  List<Object?> get props => [scheduledDate];
}

class AddTaskToScheduleEvent extends DailyScheduleEvent {
  final DailyScheduleItem scheduleItem;

  const AddTaskToScheduleEvent(this.scheduleItem);

  @override
  List<Object?> get props => [scheduleItem];
}

class RemoveFromScheduleEvent extends DailyScheduleEvent {
  final String scheduleItemId;

  const RemoveFromScheduleEvent(this.scheduleItemId);

  @override
  List<Object?> get props => [scheduleItemId];
}

class MarkScheduleCompleteEvent extends DailyScheduleEvent {
  final String scheduleItemId;
  final bool completed;

  const MarkScheduleCompleteEvent(this.scheduleItemId, this.completed);

  @override
  List<Object?> get props => [scheduleItemId, completed];
}

class CheckScheduleConflictEvent extends DailyScheduleEvent {
  final String scheduledDate;
  final String startTime;
  final String endTime;

  const CheckScheduleConflictEvent(
    this.scheduledDate,
    this.startTime,
    this.endTime,
  );

  @override
  List<Object?> get props => [scheduledDate, startTime, endTime];
}

class RefreshScheduleEvent extends DailyScheduleEvent {
  final String scheduledDate;

  const RefreshScheduleEvent(this.scheduledDate);

  @override
  List<Object?> get props => [scheduledDate];
}
