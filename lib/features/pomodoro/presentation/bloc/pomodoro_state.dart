part of 'pomodoro_bloc.dart';

abstract class PomodoroState extends Equatable {
  const PomodoroState();

  @override
  List<Object?> get props => [];
}

class PomodoroInitialState extends PomodoroState {
  const PomodoroInitialState();
}

class PomodoroLoadingState extends PomodoroState {
  const PomodoroLoadingState();
}

class PomodoroIdleState extends PomodoroState {
  final TimerPhase phase;
  final int remainingSeconds;
  final int workDuration;
  final int breakDuration;
  final String? selectedTaskId;

  const PomodoroIdleState({
    required this.phase,
    required this.remainingSeconds,
    required this.workDuration,
    required this.breakDuration,
    this.selectedTaskId,
  });

  @override
  List<Object?> get props => [
    phase,
    remainingSeconds,
    workDuration,
    breakDuration,
    selectedTaskId,
  ];
}

class PomodoroRunningState extends PomodoroState {
  final TimerPhase phase;
  final int remainingSeconds;
  final int sessionCount;
  final String? selectedTaskId;

  const PomodoroRunningState({
    required this.phase,
    required this.remainingSeconds,
    required this.sessionCount,
    this.selectedTaskId,
  });

  @override
  List<Object?> get props => [
    phase,
    remainingSeconds,
    sessionCount,
    selectedTaskId,
  ];
}

class PomodoroTimerUpdatedState extends PomodoroState {
  final TimerPhase phase;
  final int remainingSeconds;
  final int sessionCount;
  final String? selectedTaskId;

  const PomodoroTimerUpdatedState({
    required this.phase,
    required this.remainingSeconds,
    required this.sessionCount,
    this.selectedTaskId,
  });

  @override
  List<Object?> get props => [
    phase,
    remainingSeconds,
    sessionCount,
    selectedTaskId,
  ];
}

class PomodoroPhaseCompletedState extends PomodoroState {
  final TimerPhase completedPhase;
  final TimerPhase nextPhase;
  final String? selectedTaskId;

  const PomodoroPhaseCompletedState({
    required this.completedPhase,
    required this.nextPhase,
    this.selectedTaskId,
  });

  @override
  List<Object?> get props => [completedPhase, nextPhase, selectedTaskId];
}

class PomodoroSessionSavedState extends PomodoroState {
  final String sessionId;
  final String? selectedTaskId;

  const PomodoroSessionSavedState({
    required this.sessionId,
    this.selectedTaskId,
  });

  @override
  List<Object?> get props => [sessionId, selectedTaskId];
}

class PomodoroHistoryLoadedState extends PomodoroState {
  final List<PomodoroSession> sessions;

  const PomodoroHistoryLoadedState(this.sessions);

  @override
  List<Object?> get props => [sessions];
}

class PomodoroErrorState extends PomodoroState {
  final String message;

  const PomodoroErrorState(this.message);

  @override
  List<Object?> get props => [message];
}
