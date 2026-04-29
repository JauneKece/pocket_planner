import '../entities/pomodoro_session.dart';

abstract class PomodoroRepository {
  Future<PomodoroSession> createSession(PomodoroSession session);
  Future<bool> updateSession(PomodoroSession session);
  Future<bool> deleteSession(String sessionId);
  Future<PomodoroSession?> getSessionById(String sessionId);
  Future<List<PomodoroSession>> getAllSessions();
  Future<List<PomodoroSession>> getSessionsByTaskId(String taskId);
  Future<List<PomodoroSession>> getSessionsByDate(DateTime date);
  Future<int> getTotalSessionsByTask(String taskId);
  Future<int> getTotalFocusMinutes(DateTime startDate, DateTime endDate);
}
