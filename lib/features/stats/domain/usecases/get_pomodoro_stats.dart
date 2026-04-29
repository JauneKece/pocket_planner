import '../entities/pomodoro_stats.dart';
import '../repositories/stats_repository.dart';

class GetPomodoroStats {
  final StatsRepository repository;

  GetPomodoroStats(this.repository);

  Future<PomodoroStats> call() async {
    return await repository.getPomodoroStats();
  }
}
