import '../entities/habit_log.dart';
import '../repositories/habit_repository.dart';

class LogHabitCompletion {
  final HabitRepository repository;

  LogHabitCompletion(this.repository);

  Future<void> call(HabitLog log) async {
    return await repository.logHabitCompletion(log);
  }
}
