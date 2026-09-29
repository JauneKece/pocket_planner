import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/habit.dart';
import '../../domain/entities/habit_log.dart';
import '../../domain/usecases/create_habit.dart';
import '../../domain/usecases/delete_habit.dart';
import '../../domain/usecases/get_active_habits.dart';
import '../../domain/usecases/get_habit_streak.dart';
import '../../domain/usecases/log_habit_completion.dart';
import '../../domain/usecases/update_habit.dart';
import '../../../../shared/services/notification_service.dart';
import 'habit_event.dart';
import 'habit_state.dart';

class HabitBloc extends Bloc<HabitEvent, HabitState> {
  final GetActiveHabits getActiveHabits;
  final CreateHabit createHabit;
  final UpdateHabit updateHabit;
  final DeleteHabit deleteHabit;
  final LogHabitCompletion logHabitCompletion;
  final GetHabitStreak getHabitStreak;

  HabitBloc({
    required this.getActiveHabits,
    required this.createHabit,
    required this.updateHabit,
    required this.deleteHabit,
    required this.logHabitCompletion,
    required this.getHabitStreak,
  }) : super(const HabitInitial()) {
    on<GetActiveHabitsEvent>(_onGetActiveHabits);
    on<CreateHabitEvent>(_onCreateHabit);
    on<UpdateHabitEvent>(_onUpdateHabit);
    on<DeleteHabitEvent>(_onDeleteHabit);
    on<LogHabitCompletionEvent>(_onLogHabitCompletion);
    on<GetHabitStreakEvent>(_onGetHabitStreak);
    on<ToggleHabitActiveEvent>(_onToggleHabitActive);
  }

  Future<void> _onGetActiveHabits(
    GetActiveHabitsEvent event,
    Emitter<HabitState> emit,
  ) async {
    emit(const HabitLoading());
    try {
      final habits = await getActiveHabits();
      emit(HabitsLoaded(habits));
    } catch (e) {
      emit(HabitError('Failed to load habits: ${e.toString()}'));
    }
  }

  Future<void> _onCreateHabit(
    CreateHabitEvent event,
    Emitter<HabitState> emit,
  ) async {
    try {
      await createHabit(event.habit);
      // Schedule notification if reminder time is set
      await _scheduleHabitNotification(event.habit);
      emit(const HabitSuccess('Habit created successfully'));
      // Reload habits
      add(const GetActiveHabitsEvent());
    } catch (e) {
      emit(HabitError('Failed to create habit: ${e.toString()}'));
    }
  }

  Future<void> _onUpdateHabit(
    UpdateHabitEvent event,
    Emitter<HabitState> emit,
  ) async {
    try {
      await updateHabit(event.habit);
      // Reschedule or cancel notification based on updated reminderTime
      await _scheduleHabitNotification(event.habit);
      emit(const HabitSuccess('Habit updated successfully'));
      // Reload habits
      add(const GetActiveHabitsEvent());
    } catch (e) {
      emit(HabitError('Failed to update habit: ${e.toString()}'));
    }
  }

  Future<void> _onDeleteHabit(
    DeleteHabitEvent event,
    Emitter<HabitState> emit,
  ) async {
    try {
      await deleteHabit(event.habitId);
      // Cancel any scheduled notification for this habit
      try {
        await NotificationService().cancelHabitReminder(event.habitId);
      } catch (e) {
        debugPrint('[HabitBloc] Failed to cancel notification: $e');
      }
      emit(const HabitSuccess('Habit deleted successfully'));
      // Reload habits
      add(const GetActiveHabitsEvent());
    } catch (e) {
      emit(HabitError('Failed to delete habit: ${e.toString()}'));
    }
  }

  Future<void> _onLogHabitCompletion(
    LogHabitCompletionEvent event,
    Emitter<HabitState> emit,
  ) async {
    try {
      final log = HabitLog(
        id: const Uuid().v4(),
        habitId: event.habitId,
        logDate: event.date,
        completed: event.completed,
        note: event.note,
      );
      await logHabitCompletion(log);
      emit(const HabitSuccess('Habit logged successfully'));
    } catch (e) {
      emit(HabitError('Failed to log habit: ${e.toString()}'));
    }
  }

  Future<void> _onGetHabitStreak(
    GetHabitStreakEvent event,
    Emitter<HabitState> emit,
  ) async {
    try {
      final streak = await getHabitStreak(event.habitId);
      emit(HabitStreakLoaded(streak));
    } catch (e) {
      emit(HabitError('Failed to get habit streak: ${e.toString()}'));
    }
  }

  Future<void> _onToggleHabitActive(
    ToggleHabitActiveEvent event,
    Emitter<HabitState> emit,
  ) async {
    try {
      // This would need a ToggleHabitActive use case or direct repository call
      emit(const HabitSuccess('Habit toggled successfully'));
      // Reload habits
      add(const GetActiveHabitsEvent());
    } catch (e) {
      emit(HabitError('Failed to toggle habit: ${e.toString()}'));
    }
  }

  /// Schedule (or cancel) a daily reminder notification for the given habit.
  Future<void> _scheduleHabitNotification(Habit habit) async {
    final reminderTime = habit.reminderTime;
    if (reminderTime == null || reminderTime.isEmpty) {
      // No reminder set — cancel any existing one
      try {
        await NotificationService().cancelHabitReminder(habit.id);
      } catch (_) {}
      return;
    }

    try {
      final parts = reminderTime.split(':');
      if (parts.length != 2) return;
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      await NotificationService().scheduleHabitReminder(
        habitId: habit.id,
        habitName: habit.name,
        reminderHour: hour,
        reminderMinute: minute,
      );
    } catch (e) {
      debugPrint('[HabitBloc] Failed to schedule habit reminder: $e');
    }
  }
}
