import 'package:equatable/equatable.dart';
import '../../domain/entities/habit.dart';

abstract class HabitState extends Equatable {
  const HabitState();

  @override
  List<Object?> get props => [];
}

class HabitInitial extends HabitState {
  const HabitInitial();
}

class HabitLoading extends HabitState {
  const HabitLoading();
}

class HabitsLoaded extends HabitState {
  final List<Habit> habits;

  const HabitsLoaded(this.habits);

  @override
  List<Object?> get props => [habits];
}

class HabitSuccess extends HabitState {
  final String message;

  const HabitSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class HabitError extends HabitState {
  final String message;

  const HabitError(this.message);

  @override
  List<Object?> get props => [message];
}

class HabitStreakLoaded extends HabitState {
  final int streak;

  const HabitStreakLoaded(this.streak);

  @override
  List<Object?> get props => [streak];
}
