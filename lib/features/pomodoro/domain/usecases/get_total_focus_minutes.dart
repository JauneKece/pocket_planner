import '../repositories/pomodoro_repository.dart';

class GetTotalFocusMinutes {
  final PomodoroRepository repository;

  GetTotalFocusMinutes(this.repository);

  Future<int> call(DateTime startDate, DateTime endDate) {
    return repository.getTotalFocusMinutes(startDate, endDate);
  }
}
