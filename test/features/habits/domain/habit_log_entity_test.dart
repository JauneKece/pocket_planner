import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_planner/features/habits/domain/entities/habit_log.dart';

void main() {
  group('HabitLog Entity Tests', () {
    const testLog = HabitLog(
      id: 'log_1',
      habitId: 'habit_1',
      logDate: '2025-04-27',
      completed: true,
      note: 'Completed morning run',
    );

    test('HabitLog should create instance with all properties', () {
      expect(testLog.id, 'log_1');
      expect(testLog.habitId, 'habit_1');
      expect(testLog.logDate, '2025-04-27');
      expect(testLog.completed, true);
      expect(testLog.note, 'Completed morning run');
    });

    test('HabitLog copyWith should create a copy with modified properties', () {
      final copiedLog = testLog.copyWith(completed: false, note: 'Skipped');

      expect(copiedLog.id, testLog.id);
      expect(copiedLog.habitId, testLog.habitId);
      expect(copiedLog.logDate, testLog.logDate);
      expect(copiedLog.completed, false);
      expect(copiedLog.note, 'Skipped');
    });

    test('HabitLog should support equality comparison', () {
      const log1 = HabitLog(
        id: 'log_1',
        habitId: 'habit_1',
        logDate: '2025-04-27',
        completed: true,
      );

      const log2 = HabitLog(
        id: 'log_1',
        habitId: 'habit_1',
        logDate: '2025-04-27',
        completed: true,
      );

      expect(log1, log2);
    });

    test('HabitLog with different completion status should not be equal', () {
      const log1 = HabitLog(
        id: 'log_1',
        habitId: 'habit_1',
        logDate: '2025-04-27',
        completed: true,
      );

      const log2 = HabitLog(
        id: 'log_1',
        habitId: 'habit_1',
        logDate: '2025-04-27',
        completed: false,
      );

      expect(log1 != log2, true);
    });

    test('HabitLog copyWith with null values should preserve original', () {
      final copiedLog = testLog.copyWith();

      expect(copiedLog, testLog);
    });
  });
}
