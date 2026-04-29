part of 'calendar_bloc.dart';

abstract class CalendarEvent extends Equatable {
  const CalendarEvent();
}

class LoadTimeBlocksEvent extends CalendarEvent {
  @override
  List<Object?> get props => [];
}

class LoadTimeBlocksByDateEvent extends CalendarEvent {
  final DateTime date;

  const LoadTimeBlocksByDateEvent(this.date);

  @override
  List<Object?> get props => [date];
}

class CreateTimeBlockEvent extends CalendarEvent {
  final TimeBlock block;

  const CreateTimeBlockEvent(this.block);

  @override
  List<Object?> get props => [block];
}

class UpdateTimeBlockEvent extends CalendarEvent {
  final TimeBlock block;

  const UpdateTimeBlockEvent(this.block);

  @override
  List<Object?> get props => [block];
}

class DeleteTimeBlockEvent extends CalendarEvent {
  final String blockId;

  const DeleteTimeBlockEvent(this.blockId);

  @override
  List<Object?> get props => [blockId];
}

class ChangeSelectedDateEvent extends CalendarEvent {
  final DateTime date;

  const ChangeSelectedDateEvent(this.date);

  @override
  List<Object?> get props => [date];
}

class RefreshTimeBlocksEvent extends CalendarEvent {
  @override
  List<Object?> get props => [];
}
