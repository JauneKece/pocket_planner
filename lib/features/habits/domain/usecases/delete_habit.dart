import '../repositories/habit_repository.dart';

class DeleteHabit {
  final HabitRepository repository;

  DeleteHabit(this.repository);

  Future<void> call(String habitId) async {
    return await repository.deleteHabit(habitId);
  }
}
