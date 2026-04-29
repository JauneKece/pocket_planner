import 'package:equatable/equatable.dart';
import '../../domain/entities/habit.dart';

abstract class HabitEvent extends Equatable {
  const HabitEvent();

  @override
  List<Object?> get props => [];
}

class GetActiveHabitsEvent extends HabitEvent {
  const GetActiveHabitsEvent();
}

class CreateHabitEvent extends HabitEvent {
  final Habit habit;

  const CreateHabitEvent(this.habit);

  @override
  List<Object?> get props => [habit];
}

class UpdateHabitEvent extends HabitEvent {
  final Habit habit;

  const UpdateHabitEvent(this.habit);

  @override
  List<Object?> get props => [habit];
}

class DeleteHabitEvent extends HabitEvent {
  final String habitId;

  const DeleteHabitEvent(this.habitId);

  @override
  List<Object?> get props => [habitId];
}

class LogHabitCompletionEvent extends HabitEvent {
  final String habitId;
  final String date;
  final bool completed;
  final String? note;

  const LogHabitCompletionEvent({
    required this.habitId,
    required this.date,
    required this.completed,
    this.note,
  });

  @override
  List<Object?> get props => [habitId, date, completed, note];
}

class GetHabitStreakEvent extends HabitEvent {
  final String habitId;

  const GetHabitStreakEvent(this.habitId);

  @override
  List<Object?> get props => [habitId];
}

class ToggleHabitActiveEvent extends HabitEvent {
  final String habitId;
  final bool active;

  const ToggleHabitActiveEvent({required this.habitId, required this.active});

  @override
  List<Object?> get props => [habitId, active];
}
