import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/habit.dart';
import '../../domain/entities/habit_log.dart';
import '../../domain/repositories/habit_repository.dart';

part 'habit_detail_state.dart';

class HabitDetailCubit extends Cubit<HabitDetailState> {
  final HabitRepository repository;

  HabitDetailCubit({required this.repository})
    : super(const HabitDetailInitial());

  Future<void> loadHabitDetail(String habitId) async {
    emit(const HabitDetailLoading());
    try {
      final habit = await repository.getHabitById(habitId);
      if (habit == null) {
        emit(const HabitDetailError('Habit not found'));
        return;
      }

      final logs = await repository.getHabitLogs(habitId);
      final streak = await repository.getHabitStreak(habitId);
      final completionRate = await repository.getCompletionRate(habitId, 30);

      emit(
        HabitDetailLoaded(
          habit: habit,
          logs: logs,
          streak: streak,
          completionRate30Days: completionRate,
        ),
      );
    } catch (e) {
      emit(HabitDetailError('Failed to load habit: ${e.toString()}'));
    }
  }

  Future<void> toggleHabitCompletion(String habitId, bool completed) async {
    if (state is! HabitDetailLoaded) return;

    final currentState = state as HabitDetailLoaded;
    final today =
        '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}';

    try {
      final log = HabitLog(
        id: habitId,
        habitId: habitId,
        logDate: today,
        completed: completed,
      );

      await repository.logHabitCompletion(log);

      // Reload detail
      await loadHabitDetail(habitId);
    } catch (e) {
      emit(HabitDetailError('Failed to log habit: ${e.toString()}'));
    }
  }

  Future<void> updateHabit(Habit habit) async {
    try {
      await repository.updateHabit(habit);
      await loadHabitDetail(habit.id);
    } catch (e) {
      emit(HabitDetailError('Failed to update habit: ${e.toString()}'));
    }
  }

  Future<void> deleteHabit(String habitId) async {
    try {
      await repository.deleteHabit(habitId);
      emit(const HabitDetailDeleted());
    } catch (e) {
      emit(HabitDetailError('Failed to delete habit: ${e.toString()}'));
    }
  }

  bool isTodayCompleted() {
    if (state is! HabitDetailLoaded) return false;

    final currentState = state as HabitDetailLoaded;
    final today =
        '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}';

    return currentState.logs.any(
      (log) => log.logDate == today && log.completed,
    );
  }
}
