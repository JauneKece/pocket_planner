import 'dart:async';

/// Service untuk mengelola Pomodoro timer dengan durasi work/break
class PomodoroTimerService {
  static const int defaultWorkDuration = 1500; // 25 menit dalam detik
  static const int defaultBreakDuration = 300; // 5 menit dalam detik
  static const int longBreakDuration = 900; // 15 menit dalam detik

  Timer? _timer;
  int _remainingSeconds = 0;
  bool _isRunning = false;
  TimerPhase _currentPhase = TimerPhase.work;
  int _sessionCount = 0; // Hitung sesi untuk long break setiap 4 sesi

  // Stream untuk update timer
  final StreamController<TimerUpdate> _timerUpdateController =
      StreamController<TimerUpdate>.broadcast();

  Stream<TimerUpdate> get timerUpdates => _timerUpdateController.stream;

  // Getters
  int get remainingSeconds => _remainingSeconds;
  bool get isRunning => _isRunning;
  TimerPhase get currentPhase => _currentPhase;

  void initialize(int workDuration, int breakDuration) {
    _remainingSeconds = workDuration;
  }

  void start() {
    if (_isRunning) return;

    _isRunning = true;
    if (_remainingSeconds == 0) {
      _remainingSeconds = defaultWorkDuration;
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _remainingSeconds--;

      _timerUpdateController.add(
        TimerUpdate(
          remainingSeconds: _remainingSeconds,
          isRunning: _isRunning,
          phase: _currentPhase,
          sessionCount: _sessionCount,
        ),
      );

      if (_remainingSeconds <= 0) {
        _onPhaseComplete();
      }
    });
  }

  void pause() {
    if (!_isRunning) return;
    _isRunning = false;
    _timer?.cancel();
    _timerUpdateController.add(
      TimerUpdate(
        remainingSeconds: _remainingSeconds,
        isRunning: _isRunning,
        phase: _currentPhase,
        sessionCount: _sessionCount,
      ),
    );
  }

  void resume() {
    if (_isRunning || _remainingSeconds == 0) return;
    start();
  }

  void skip() {
    _timer?.cancel();
    _isRunning = false;
    _onPhaseComplete();
  }

  void reset() {
    _timer?.cancel();
    _isRunning = false;
    _remainingSeconds = defaultWorkDuration;
    _currentPhase = TimerPhase.work;
    _sessionCount = 0;

    _timerUpdateController.add(
      TimerUpdate(
        remainingSeconds: _remainingSeconds,
        isRunning: _isRunning,
        phase: _currentPhase,
        sessionCount: _sessionCount,
      ),
    );
  }

  void setWorkDuration(int seconds) {
    if (!_isRunning && _currentPhase == TimerPhase.work) {
      _remainingSeconds = seconds;
      _timerUpdateController.add(
        TimerUpdate(
          remainingSeconds: _remainingSeconds,
          isRunning: _isRunning,
          phase: _currentPhase,
          sessionCount: _sessionCount,
        ),
      );
    }
  }

  void setBreakDuration(int seconds) {
    if (!_isRunning && _currentPhase == TimerPhase.shortBreak) {
      _remainingSeconds = seconds;
      _timerUpdateController.add(
        TimerUpdate(
          remainingSeconds: _remainingSeconds,
          isRunning: _isRunning,
          phase: _currentPhase,
          sessionCount: _sessionCount,
        ),
      );
    }
  }

  void _onPhaseComplete() {
    _timer?.cancel();
    _isRunning = false;

    if (_currentPhase == TimerPhase.work) {
      _sessionCount++;
      // Long break setiap 4 sesi
      if (_sessionCount % 4 == 0) {
        _currentPhase = TimerPhase.longBreak;
        _remainingSeconds = longBreakDuration;
      } else {
        _currentPhase = TimerPhase.shortBreak;
        _remainingSeconds = defaultBreakDuration;
      }
    } else {
      _currentPhase = TimerPhase.work;
      _remainingSeconds = defaultWorkDuration;
    }

    _timerUpdateController.add(
      TimerUpdate(
        remainingSeconds: _remainingSeconds,
        isRunning: _isRunning,
        phase: _currentPhase,
        sessionCount: _sessionCount,
        phaseCompleted: true,
      ),
    );
  }

  void dispose() {
    _timer?.cancel();
    _timerUpdateController.close();
  }
}

enum TimerPhase {
  work('Work'),
  shortBreak('Break'),
  longBreak('Long Break');

  final String label;
  const TimerPhase(this.label);
}

class TimerUpdate {
  final int remainingSeconds;
  final bool isRunning;
  final TimerPhase phase;
  final int sessionCount;
  final bool phaseCompleted;

  TimerUpdate({
    required this.remainingSeconds,
    required this.isRunning,
    required this.phase,
    required this.sessionCount,
    this.phaseCompleted = false,
  });
}
