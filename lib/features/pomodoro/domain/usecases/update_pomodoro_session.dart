import '../entities/pomodoro_session.dart';
import '../repositories/pomodoro_repository.dart';

class UpdatePomodoroSession {
  final PomodoroRepository repository;

  UpdatePomodoroSession(this.repository);

  Future<bool> call(PomodoroSession session) {
    return repository.updateSession(session);
  }
}
