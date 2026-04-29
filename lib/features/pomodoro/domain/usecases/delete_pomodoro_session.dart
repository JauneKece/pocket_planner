import '../repositories/pomodoro_repository.dart';

class DeletePomodoroSession {
  final PomodoroRepository repository;

  DeletePomodoroSession(this.repository);

  Future<bool> call(String sessionId) {
    return repository.deleteSession(sessionId);
  }
}
