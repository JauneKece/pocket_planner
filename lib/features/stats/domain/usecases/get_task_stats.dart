import '../entities/task_stats.dart';
import '../repositories/stats_repository.dart';

class GetTaskStats {
  final StatsRepository repository;

  GetTaskStats(this.repository);

  Future<TaskStats> call() async {
    return await repository.getTaskStats();
  }
}
