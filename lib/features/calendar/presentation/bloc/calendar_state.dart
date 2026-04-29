part of 'calendar_bloc.dart';

abstract class CalendarState extends Equatable {
  const CalendarState();
}

class CalendarInitial extends CalendarState {
  @override
  List<Object?> get props => [];
}

class CalendarLoading extends CalendarState {
  @override
  List<Object?> get props => [];
}

class TimeBlocksLoaded extends CalendarState {
  final List<TimeBlock> timeBlocks;
  final DateTime selectedDate;

  const TimeBlocksLoaded(this.timeBlocks, this.selectedDate);

  @override
  List<Object?> get props => [timeBlocks, selectedDate];
}

class CalendarError extends CalendarState {
  final String message;

  const CalendarError(this.message);

  @override
  List<Object?> get props => [message];
}

class TimeBlockCreated extends CalendarState {
  final TimeBlock block;

  const TimeBlockCreated(this.block);

  @override
  List<Object?> get props => [block];
}

class TimeBlockUpdated extends CalendarState {
  final TimeBlock block;

  const TimeBlockUpdated(this.block);

  @override
  List<Object?> get props => [block];
}

class TimeBlockDeleted extends CalendarState {
  final String blockId;

  const TimeBlockDeleted(this.blockId);

  @override
  List<Object?> get props => [blockId];
}

class ConflictDetected extends CalendarState {
  final TimeBlock conflictingBlock;
  final List<TimeBlock> conflicts;

  const ConflictDetected(this.conflictingBlock, this.conflicts);

  @override
  List<Object?> get props => [conflictingBlock, conflicts];
}
