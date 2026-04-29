import '../entities/habit.dart';
import '../repositories/habit_repository.dart';

class GetActiveHabits {
  final HabitRepository repository;

  GetActiveHabits(this.repository);

  Future<List<Habit>> call() async {
    return await repository.getActiveHabits();
  }
}
