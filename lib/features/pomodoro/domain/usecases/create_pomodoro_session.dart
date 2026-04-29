import '../entities/pomodoro_session.dart';
import '../repositories/pomodoro_repository.dart';

class CreatePomodoroSession {
  final PomodoroRepository repository;

  CreatePomodoroSession(this.repository);

  Future<PomodoroSession> call(PomodoroSession session) {
    return repository.createSession(session);
  }
}
