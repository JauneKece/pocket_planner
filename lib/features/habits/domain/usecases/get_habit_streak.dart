import '../repositories/habit_repository.dart';

class GetHabitStreak {
  final HabitRepository repository;

  GetHabitStreak(this.repository);

  Future<int> call(String habitId) async {
    return await repository.getHabitStreak(habitId);
  }
}
