import 'package:equatable/equatable.dart';
import '../../domain/entities/daily_schedule_item.dart';

abstract class DailyScheduleState extends Equatable {
  const DailyScheduleState();

  @override
  List<Object?> get props => [];
}

class DailyScheduleInitial extends DailyScheduleState {
  const DailyScheduleInitial();
}

class DailyScheduleLoading extends DailyScheduleState {
  const DailyScheduleLoading();
}

class DailyScheduleLoaded extends DailyScheduleState {
  final List<DailyScheduleItem> scheduleItems;
  final String scheduledDate;

  const DailyScheduleLoaded(this.scheduleItems, this.scheduledDate);

  @override
  List<Object?> get props => [scheduleItems, scheduledDate];
}

class ConflictDetected extends DailyScheduleState {
  final List<ScheduleConflict> conflicts;
  final String scheduledDate;

  const ConflictDetected(this.conflicts, this.scheduledDate);

  @override
  List<Object?> get props => [conflicts, scheduledDate];
}

class ScheduleItemAdded extends DailyScheduleState {
  final DailyScheduleItem scheduleItem;

  const ScheduleItemAdded(this.scheduleItem);

  @override
  List<Object?> get props => [scheduleItem];
}

class ScheduleItemRemoved extends DailyScheduleState {
  final String scheduleItemId;

  const ScheduleItemRemoved(this.scheduleItemId);

  @override
  List<Object?> get props => [scheduleItemId];
}

class ScheduleItemCompleted extends DailyScheduleState {
  final String scheduleItemId;
  final bool completed;

  const ScheduleItemCompleted(this.scheduleItemId, this.completed);

  @override
  List<Object?> get props => [scheduleItemId, completed];
}

class DailyScheduleError extends DailyScheduleState {
  final String message;

  const DailyScheduleError(this.message);

  @override
  List<Object?> get props => [message];
}
