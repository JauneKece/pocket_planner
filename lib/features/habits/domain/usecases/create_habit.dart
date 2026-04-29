import '../entities/habit.dart';
import '../repositories/habit_repository.dart';

class CreateHabit {
  final HabitRepository repository;

  CreateHabit(this.repository);

  Future<void> call(Habit habit) async {
    return await repository.createHabit(habit);
  }
}
