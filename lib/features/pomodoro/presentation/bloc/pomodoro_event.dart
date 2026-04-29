part of 'pomodoro_bloc.dart';

abstract class PomodoroEvent extends Equatable {
  const PomodoroEvent();

  @override
  List<Object?> get props => [];
}

class PomodoroInitialize extends PomodoroEvent {
  final String? taskId;

  const PomodoroInitialize({this.taskId});

  @override
  List<Object?> get props => [taskId];
}

class PomodoroStart extends PomodoroEvent {
  const PomodoroStart();
}

class PomodoroResume extends PomodoroEvent {
  const PomodoroResume();
}

class PomodoroTimerUpdated extends PomodoroEvent {
  final TimerUpdate update;

  const PomodoroTimerUpdated(this.update);

  @override
  List<Object?> get props => [update.remainingSeconds, update.phase];
}

class PomodoroSessionCompleted extends PomodoroEvent {
  final String sessionId;

  const PomodoroSessionCompleted(this.sessionId);

  @override
  List<Object?> get props => [sessionId];
}

class PausePomodoroTimer extends PomodoroEvent {
  const PausePomodoroTimer();
}

class SkipPomodoroPhase extends PomodoroEvent {
  const SkipPomodoroPhase();
}

class ResetPomodoroTimer extends PomodoroEvent {
  const ResetPomodoroTimer();
}

class LoadPomodoroHistory extends PomodoroEvent {
  const LoadPomodoroHistory();
}

class LoadSessionsByTask extends PomodoroEvent {
  final String taskId;

  const LoadSessionsByTask(this.taskId);

  @override
  List<Object?> get props => [taskId];
}

class SetTaskForSession extends PomodoroEvent {
  final String taskId;

  const SetTaskForSession(this.taskId);

  @override
  List<Object?> get props => [taskId];
}
