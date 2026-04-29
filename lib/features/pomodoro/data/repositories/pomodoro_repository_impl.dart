import '../../domain/entities/pomodoro_session.dart';
import '../../domain/repositories/pomodoro_repository.dart';
import '../dao/pomodoro_session_dao.dart';

class PomodoroRepositoryImpl implements PomodoroRepository {
  final PomodoroSessionDao dao;

  PomodoroRepositoryImpl(this.dao);

  @override
  Future<PomodoroSession> createSession(PomodoroSession session) {
    return dao.insertSession(session);
  }

  @override
  Future<bool> updateSession(PomodoroSession session) {
    return dao.updateSession(session);
  }

  @override
  Future<bool> deleteSession(String sessionId) {
    return dao.deleteSession(sessionId);
  }

  @override
  Future<PomodoroSession?> getSessionById(String sessionId) {
    return dao.getSessionById(sessionId);
  }

  @override
  Future<List<PomodoroSession>> getAllSessions() {
    return dao.getAllSessions();
  }

  @override
  Future<List<PomodoroSession>> getSessionsByTaskId(String taskId) {
    return dao.getSessionsByTaskId(taskId);
  }

  @override
  Future<List<PomodoroSession>> getSessionsByDate(DateTime date) {
    return dao.getSessionsByDate(date);
  }

  @override
  Future<int> getTotalSessionsByTask(String taskId) {
    return dao.getTotalSessionsByTask(taskId);
  }

  @override
  Future<int> getTotalFocusMinutes(DateTime startDate, DateTime endDate) {
    return dao.getTotalFocusMinutes(startDate, endDate);
  }
}
