import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/pomodoro_session.dart';
import '../../domain/repositories/pomodoro_repository.dart';
import '../../domain/usecases/create_pomodoro_session.dart';
import '../../domain/usecases/get_all_pomodoro_sessions.dart';
import '../../domain/usecases/get_sessions_by_task_id.dart';
import '../../domain/usecases/update_pomodoro_session.dart';
import '../../../../shared/services/pomodoro_timer_service.dart';

part 'pomodoro_event.dart';
part 'pomodoro_state.dart';

class PomodoroBloc extends Bloc<PomodoroEvent, PomodoroState> {
  final PomodoroRepository repository;
  final CreatePomodoroSession createSessionUseCase;
  final GetAllPomodoroSessions getAllSessionsUseCase;
  final GetSessionsByTaskId getSessionsByTaskIdUseCase;
  final UpdatePomodoroSession updateSessionUseCase;

  late PomodoroTimerService _timerService;
  late StreamSubscription<TimerUpdate> _timerSubscription;
  String? _currentTaskId;
  String? _currentSessionId;
  DateTime? _sessionStartTime;

  PomodoroBloc({
    required this.repository,
    required this.createSessionUseCase,
    required this.getAllSessionsUseCase,
    required this.getSessionsByTaskIdUseCase,
    required this.updateSessionUseCase,
  }) : super(const PomodoroInitialState()) {
    on<PomodoroInitialize>(_onInitialize);
    on<PomodoroStart>(_onStart);
    on<PausePomodoroTimer>(_onPause);
    on<PomodoroResume>(_onResume);
    on<SkipPomodoroPhase>(_onSkip);
    on<ResetPomodoroTimer>(_onReset);
    on<PomodoroTimerUpdated>(_onTimerUpdated);
    on<PomodoroSessionCompleted>(_onSessionCompleted);
    on<LoadPomodoroHistory>(_onLoadHistory);
    on<LoadSessionsByTask>(_onLoadSessionsByTask);
    on<SetTaskForSession>(_onSetTask);

    _initializeTimer();
  }

  void _initializeTimer() {
    _timerService = PomodoroTimerService();
    _timerSubscription = _timerService.timerUpdates.listen((update) {
      add(PomodoroTimerUpdated(update));
    });
  }

  Future<void> _onInitialize(
    PomodoroInitialize event,
    Emitter<PomodoroState> emit,
  ) async {
    try {
      emit(const PomodoroLoadingState());
      _currentTaskId = event.taskId;
      _timerService.reset();
      emit(
        PomodoroIdleState(
          phase: _timerService.currentPhase,
          remainingSeconds: _timerService.remainingSeconds,
          workDuration: PomodoroTimerService.defaultWorkDuration,
          breakDuration: PomodoroTimerService.defaultBreakDuration,
          selectedTaskId: _currentTaskId,
        ),
      );
    } catch (e) {
      emit(PomodoroErrorState(e.toString()));
    }
  }

  Future<void> _onStart(
    PomodoroStart event,
    Emitter<PomodoroState> emit,
  ) async {
    try {
      _sessionStartTime = DateTime.now();
      _currentSessionId = const Uuid().v4();
      _timerService.start();
      emit(
        PomodoroRunningState(
          phase: _timerService.currentPhase,
          remainingSeconds: _timerService.remainingSeconds,
          sessionCount: 0,
          selectedTaskId: _currentTaskId,
        ),
      );
    } catch (e) {
      emit(PomodoroErrorState(e.toString()));
    }
  }

  Future<void> _onPause(
    PausePomodoroTimer event,
    Emitter<PomodoroState> emit,
  ) async {
    try {
      _timerService.pause();
      emit(
        PomodoroIdleState(
          phase: _timerService.currentPhase,
          remainingSeconds: _timerService.remainingSeconds,
          workDuration: PomodoroTimerService.defaultWorkDuration,
          breakDuration: PomodoroTimerService.defaultBreakDuration,
          selectedTaskId: _currentTaskId,
        ),
      );
    } catch (e) {
      emit(PomodoroErrorState(e.toString()));
    }
  }

  Future<void> _onResume(
    PomodoroResume event,
    Emitter<PomodoroState> emit,
  ) async {
    try {
      _timerService.resume();
      emit(
        PomodoroRunningState(
          phase: _timerService.currentPhase,
          remainingSeconds: _timerService.remainingSeconds,
          sessionCount: 0,
          selectedTaskId: _currentTaskId,
        ),
      );
    } catch (e) {
      emit(PomodoroErrorState(e.toString()));
    }
  }

  Future<void> _onSkip(
    SkipPomodoroPhase event,
    Emitter<PomodoroState> emit,
  ) async {
    try {
      _timerService.skip();
    } catch (e) {
      emit(PomodoroErrorState(e.toString()));
    }
  }

  Future<void> _onReset(
    ResetPomodoroTimer event,
    Emitter<PomodoroState> emit,
  ) async {
    try {
      _timerService.reset();
      _currentTaskId = null;
      _currentSessionId = null;
      _sessionStartTime = null;
      emit(
        PomodoroIdleState(
          phase: _timerService.currentPhase,
          remainingSeconds: _timerService.remainingSeconds,
          workDuration: PomodoroTimerService.defaultWorkDuration,
          breakDuration: PomodoroTimerService.defaultBreakDuration,
        ),
      );
    } catch (e) {
      emit(PomodoroErrorState(e.toString()));
    }
  }

  Future<void> _onTimerUpdated(
    PomodoroTimerUpdated event,
    Emitter<PomodoroState> emit,
  ) async {
    if (event.update.phaseCompleted) {
      try {
        // Simpan sesi yang selesai jika ini adalah work phase
        if (event.update.phase == TimerPhase.work &&
            _currentSessionId != null) {
          final session = PomodoroSession(
            id: _currentSessionId!,
            taskId: _currentTaskId,
            startTime: _sessionStartTime ?? DateTime.now(),
            endTime: DateTime.now(),
            duration: PomodoroTimerService.defaultWorkDuration,
            completed: true,
          );
          await createSessionUseCase(session);
        }

        emit(
          PomodoroPhaseCompletedState(
            completedPhase: event.update.phase,
            nextPhase: event.update.phase == TimerPhase.work
                ? (event.update.sessionCount % 4 == 0
                      ? TimerPhase.longBreak
                      : TimerPhase.shortBreak)
                : TimerPhase.work,
            selectedTaskId: _currentTaskId,
          ),
        );
      } catch (e) {
        emit(PomodoroErrorState(e.toString()));
      }
    } else if (event.update.isRunning) {
      emit(
        PomodoroTimerUpdatedState(
          phase: event.update.phase,
          remainingSeconds: event.update.remainingSeconds,
          sessionCount: event.update.sessionCount,
          selectedTaskId: _currentTaskId,
        ),
      );
    } else {
      emit(
        PomodoroIdleState(
          phase: event.update.phase,
          remainingSeconds: event.update.remainingSeconds,
          workDuration: PomodoroTimerService.defaultWorkDuration,
          breakDuration: PomodoroTimerService.defaultBreakDuration,
          selectedTaskId: _currentTaskId,
        ),
      );
    }
  }

  Future<void> _onSessionCompleted(
    PomodoroSessionCompleted event,
    Emitter<PomodoroState> emit,
  ) async {
    try {
      final session = PomodoroSession(
        id: event.sessionId,
        taskId: _currentTaskId,
        startTime: _sessionStartTime ?? DateTime.now(),
        endTime: DateTime.now(),
        duration: PomodoroTimerService.defaultWorkDuration,
        completed: true,
      );
      await updateSessionUseCase(session);
      emit(
        PomodoroSessionSavedState(
          sessionId: event.sessionId,
          selectedTaskId: _currentTaskId,
        ),
      );
    } catch (e) {
      emit(PomodoroErrorState(e.toString()));
    }
  }

  Future<void> _onLoadHistory(
    LoadPomodoroHistory event,
    Emitter<PomodoroState> emit,
  ) async {
    try {
      final sessions = await getAllSessionsUseCase();
      emit(PomodoroHistoryLoadedState(sessions));
    } catch (e) {
      emit(PomodoroErrorState(e.toString()));
    }
  }

  Future<void> _onLoadSessionsByTask(
    LoadSessionsByTask event,
    Emitter<PomodoroState> emit,
  ) async {
    try {
      final sessions = await getSessionsByTaskIdUseCase(event.taskId);
      emit(PomodoroHistoryLoadedState(sessions));
    } catch (e) {
      emit(PomodoroErrorState(e.toString()));
    }
  }

  Future<void> _onSetTask(
    SetTaskForSession event,
    Emitter<PomodoroState> emit,
  ) async {
    try {
      _currentTaskId = event.taskId;
      emit(
        PomodoroIdleState(
          phase: _timerService.currentPhase,
          remainingSeconds: _timerService.remainingSeconds,
          workDuration: PomodoroTimerService.defaultWorkDuration,
          breakDuration: PomodoroTimerService.defaultBreakDuration,
          selectedTaskId: _currentTaskId,
        ),
      );
    } catch (e) {
      emit(PomodoroErrorState(e.toString()));
    }
  }

  @override
  Future<void> close() async {
    _timerSubscription.cancel();
    _timerService.dispose();
    return super.close();
  }
}
