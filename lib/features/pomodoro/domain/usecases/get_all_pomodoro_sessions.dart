import '../entities/pomodoro_session.dart';
import '../repositories/pomodoro_repository.dart';

class GetAllPomodoroSessions {
  final PomodoroRepository repository;

  GetAllPomodoroSessions(this.repository);

  Future<List<PomodoroSession>> call() {
    return repository.getAllSessions();
  }
}
