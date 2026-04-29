import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:pocket_planner/features/habits/data/repositories/habit_repository_impl.dart';
import 'package:pocket_planner/features/habits/domain/entities/habit.dart';
import 'package:pocket_planner/features/habits/domain/entities/habit_log.dart';
import 'package:pocket_planner/features/habits/data/dao/habit_dao.dart';
import 'package:pocket_planner/features/habits/data/dao/habit_log_dao.dart';

import 'habit_repository_test.mocks.dart';

@GenerateMocks([HabitDao, HabitLogDao])
void main() {
  late HabitRepositoryImpl repository;
  late MockHabitDao mockHabitDao;
  late MockHabitLogDao mockHabitLogDao;

  setUp(() {
    mockHabitDao = MockHabitDao();
    mockHabitLogDao = MockHabitLogDao();
    repository = HabitRepositoryImpl(
      habitDao: mockHabitDao,
      habitLogDao: mockHabitLogDao,
    );
  });

  group('HabitRepository Tests', () {
    final testHabit = Habit(
      id: 'habit_1',
      name: 'Morning Exercise',
      frequency: 'daily',
      target: 1,
      color: 0xFF4CAF50,
      active: true,
      createdAt: DateTime.now(),
    );

    const testLog = HabitLog(
      id: 'log_1',
      habitId: 'habit_1',
      logDate: '2025-04-27',
      completed: true,
    );

    test('getActiveHabits should return list of active habits', () async {
      when(mockHabitDao.getActiveHabits()).thenAnswer((_) async => [testHabit]);

      final result = await repository.getActiveHabits();

      expect(result, [testHabit]);
      verify(mockHabitDao.getActiveHabits()).called(1);
    });

    test('createHabit should call habitDao insertHabit', () async {
      when(mockHabitDao.insertHabit(testHabit)).thenAnswer((_) async => null);

      await repository.createHabit(testHabit);

      verify(mockHabitDao.insertHabit(testHabit)).called(1);
    });

    test('updateHabit should call habitDao updateHabit', () async {
      when(mockHabitDao.updateHabit(testHabit)).thenAnswer((_) async => null);

      await repository.updateHabit(testHabit);

      verify(mockHabitDao.updateHabit(testHabit)).called(1);
    });

    test('deleteHabit should call habitDao deleteHabit', () async {
      when(mockHabitDao.deleteHabit('habit_1')).thenAnswer((_) async => null);

      await repository.deleteHabit('habit_1');

      verify(mockHabitDao.deleteHabit('habit_1')).called(1);
    });

    test('getHabitLogs should call habitLogDao getLogsByHabitId', () async {
      when(
        mockHabitLogDao.getLogsByHabitId('habit_1'),
      ).thenAnswer((_) async => [testLog]);

      final result = await repository.getHabitLogs('habit_1');

      expect(result, [testLog]);
      verify(mockHabitLogDao.getLogsByHabitId('habit_1')).called(1);
    });

    test('logHabitCompletion should call habitLogDao insertLog', () async {
      when(mockHabitLogDao.insertLog(testLog)).thenAnswer((_) async => null);

      await repository.logHabitCompletion(testLog);

      verify(mockHabitLogDao.insertLog(testLog)).called(1);
    });

    test('getHabitStreak should call habitLogDao getStreakCount', () async {
      when(
        mockHabitLogDao.getStreakCount('habit_1'),
      ).thenAnswer((_) async => 5);

      final result = await repository.getHabitStreak('habit_1');

      expect(result, 5);
      verify(mockHabitLogDao.getStreakCount('habit_1')).called(1);
    });

    test(
      'getCompletionRate should call habitLogDao getCompletionRate',
      () async {
        when(
          mockHabitLogDao.getCompletionRate('habit_1', 30),
        ).thenAnswer((_) async => 20);

        final result = await repository.getCompletionRate('habit_1', 30);

        expect(result, 20);
        verify(mockHabitLogDao.getCompletionRate('habit_1', 30)).called(1);
      },
    );
  });
}
