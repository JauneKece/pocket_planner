import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/task_stats.dart';
import '../../domain/entities/pomodoro_stats.dart';
import '../../domain/entities/habit_stats.dart';
import '../../domain/usecases/get_task_stats.dart';
import '../../domain/usecases/get_pomodoro_stats.dart';
import '../../domain/usecases/get_habit_stats.dart';

// Events
abstract class StatsEvent extends Equatable {
  const StatsEvent();

  @override
  List<Object?> get props => [];
}

class LoadStatsEvent extends StatsEvent {
  final String tabType; // 'daily', 'weekly', 'monthly'

  const LoadStatsEvent(this.tabType);

  @override
  List<Object?> get props => [tabType];
}

class RefreshStatsEvent extends StatsEvent {
  const RefreshStatsEvent();
}

// States
abstract class StatsState extends Equatable {
  const StatsState();

  @override
  List<Object?> get props => [];
}

class StatsInitialState extends StatsState {
  const StatsInitialState();
}

class StatsLoadingState extends StatsState {
  const StatsLoadingState();
}

class StatsLoadedState extends StatsState {
  final TaskStats taskStats;
  final PomodoroStats pomodoroStats;
  final HabitStats habitStats;
  final String selectedTab; // 'daily', 'weekly', 'monthly'

  const StatsLoadedState({
    required this.taskStats,
    required this.pomodoroStats,
    required this.habitStats,
    required this.selectedTab,
  });

  @override
  List<Object?> get props => [
    taskStats,
    pomodoroStats,
    habitStats,
    selectedTab,
  ];
}

class StatsErrorState extends StatsState {
  final String message;

  const StatsErrorState(this.message);

  @override
  List<Object?> get props => [message];
}

// Bloc
class StatsBloc extends Bloc<StatsEvent, StatsState> {
  final GetTaskStats getTaskStats;
  final GetPomodoroStats getPomodoroStats;
  final GetHabitStats getHabitStats;

  String _currentTab = 'daily';

  StatsBloc({
    required this.getTaskStats,
    required this.getPomodoroStats,
    required this.getHabitStats,
  }) : super(const StatsInitialState()) {
    on<LoadStatsEvent>(_onLoadStats);
    on<RefreshStatsEvent>(_onRefreshStats);
  }

  Future<void> _onLoadStats(
    LoadStatsEvent event,
    Emitter<StatsState> emit,
  ) async {
    emit(const StatsLoadingState());
    _currentTab = event.tabType;

    try {
      final taskStats = await getTaskStats();
      final pomodoroStats = await getPomodoroStats();
      final habitStats = await getHabitStats();

      emit(
        StatsLoadedState(
          taskStats: taskStats,
          pomodoroStats: pomodoroStats,
          habitStats: habitStats,
          selectedTab: _currentTab,
        ),
      );
    } catch (e) {
      emit(StatsErrorState('Failed to load stats: ${e.toString()}'));
    }
  }

  Future<void> _onRefreshStats(
    RefreshStatsEvent event,
    Emitter<StatsState> emit,
  ) async {
    try {
      final taskStats = await getTaskStats();
      final pomodoroStats = await getPomodoroStats();
      final habitStats = await getHabitStats();

      emit(
        StatsLoadedState(
          taskStats: taskStats,
          pomodoroStats: pomodoroStats,
          habitStats: habitStats,
          selectedTab: _currentTab,
        ),
      );
    } catch (e) {
      emit(StatsErrorState('Failed to refresh stats: ${e.toString()}'));
    }
  }
}
