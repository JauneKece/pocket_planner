import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_planner/features/habits/domain/entities/habit.dart';

void main() {
  group('Habit Entity Tests', () {
    final testHabit = Habit(
      id: 'habit_1',
      name: 'Morning Exercise',
      description: 'Do 30 minutes of exercise',
      frequency: 'daily',
      target: 1,
      color: 0xFF4CAF50,
      icon: '🏃',
      active: true,
      createdAt: DateTime(2026, 4, 27),
    );

    test('Habit should create instance with all properties', () {
      expect(testHabit.id, 'habit_1');
      expect(testHabit.name, 'Morning Exercise');
      expect(testHabit.description, 'Do 30 minutes of exercise');
      expect(testHabit.frequency, 'daily');
      expect(testHabit.target, 1);
      expect(testHabit.color, 0xFF4CAF50);
      expect(testHabit.icon, '🏃');
      expect(testHabit.active, true);
    });

    test('Habit copyWith should create a copy with modified properties', () {
      final copiedHabit = testHabit.copyWith(
        name: 'Updated Exercise',
        frequency: 'weekly',
      );

      expect(copiedHabit.id, testHabit.id);
      expect(copiedHabit.name, 'Updated Exercise');
      expect(copiedHabit.frequency, 'weekly');
      expect(copiedHabit.description, testHabit.description);
    });

    test('Habit should support equality comparison', () {
      final createdAt = DateTime(2026, 4, 27);
      final habit1 = Habit(
        id: 'habit_1',
        name: 'Exercise',
        frequency: 'daily',
        target: 1,
        color: 0xFF4CAF50,
        active: true,
        createdAt: createdAt,
      );

      final habit2 = Habit(
        id: 'habit_1',
        name: 'Exercise',
        frequency: 'daily',
        target: 1,
        color: 0xFF4CAF50,
        active: true,
        createdAt: createdAt,
      );

      expect(habit1, habit2);
    });

    test('Habit copyWith with null values should preserve original values', () {
      final copiedHabit = testHabit.copyWith();

      expect(copiedHabit, testHabit);
    });

    test('Habit should have correct props for equality', () {
      final habit1 = testHabit.copyWith(active: false);
      final habit2 = testHabit.copyWith(active: true);

      expect(habit1 != habit2, true);
    });
  });
}
