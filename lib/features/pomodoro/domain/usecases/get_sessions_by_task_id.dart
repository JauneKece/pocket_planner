import '../entities/pomodoro_session.dart';
import '../repositories/pomodoro_repository.dart';

class GetSessionsByTaskId {
  final PomodoroRepository repository;

  GetSessionsByTaskId(this.repository);

  Future<List<PomodoroSession>> call(String taskId) {
    return repository.getSessionsByTaskId(taskId);
  }
}
