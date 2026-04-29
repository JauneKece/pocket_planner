part of 'habit_detail_cubit.dart';

abstract class HabitDetailState extends Equatable {
  const HabitDetailState();

  @override
  List<Object?> get props => [];
}

class HabitDetailInitial extends HabitDetailState {
  const HabitDetailInitial();
}

class HabitDetailLoading extends HabitDetailState {
  const HabitDetailLoading();
}

class HabitDetailLoaded extends HabitDetailState {
  final Habit habit;
  final List<HabitLog> logs;
  final int streak;
  final int completionRate30Days;

  const HabitDetailLoaded({
    required this.habit,
    required this.logs,
    required this.streak,
    required this.completionRate30Days,
  });

  @override
  List<Object?> get props => [habit, logs, streak, completionRate30Days];
}

class HabitDetailError extends HabitDetailState {
  final String message;

  const HabitDetailError(this.message);

  @override
  List<Object?> get props => [message];
}

class HabitDetailDeleted extends HabitDetailState {
  const HabitDetailDeleted();
}
