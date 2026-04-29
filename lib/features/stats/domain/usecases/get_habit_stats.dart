import '../entities/habit_stats.dart';
import '../repositories/stats_repository.dart';

class GetHabitStats {
  final StatsRepository repository;

  GetHabitStats(this.repository);

  Future<HabitStats> call() async {
    return await repository.getHabitStats();
  }
}
