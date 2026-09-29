import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_planner/features/habits/domain/entities/habit.dart';
import 'package:pocket_planner/features/habits/domain/entities/habit_log.dart';
import 'package:pocket_planner/features/habits/presentation/bloc/habit_detail_cubit.dart';
import 'package:pocket_planner/features/habits/presentation/screens/habit_detail_screen.dart';
import 'package:pocket_planner/features/habits/domain/repositories/habit_repository.dart';

class FakeHabitRepository implements HabitRepository {
  final Habit? habitToReturn;

  FakeHabitRepository({this.habitToReturn});

  @override
  Future<Habit?> getHabitById(String id) async => habitToReturn;

  @override
  Future<List<HabitLog>> getHabitLogs(String habitId) async => [];

  @override
  Future<int> getHabitStreak(String habitId) async =>
      habitToReturn != null ? 5 : 0;

  @override
  Future<int> getCompletionRate(String habitId, int days) async =>
      habitToReturn != null ? 20 : 0;

  @override
  Future<List<Habit>> getActiveHabits() async => [];

  @override
  Future<List<Habit>> getAllHabits() async => [];

  @override
  Future<void> createHabit(Habit habit) async {}

  Future<void> saveHabit(Habit habit) async {}

  @override
  Future<void> updateHabit(Habit habit) async {}

  @override
  Future<void> deleteHabit(String id) async {}

  @override
  Future<void> toggleHabitActive(String id, bool active) async {}

  @override
  Future<void> logHabitCompletion(HabitLog log) async {}

  Future<void> removeHabitLog(String habitId, String date) async {}
}

void main() {
  group('HabitDetailScreen Widget Tests', () {
    testWidgets(
      'HabitDetailScreen should display loading indicator initially',
      (WidgetTester tester) async {
        final fakeRepository = FakeHabitRepository(habitToReturn: null);

        await tester.pumpWidget(
          MaterialApp(
            home: BlocProvider(
              create: (context) => HabitDetailCubit(repository: fakeRepository),
              child: const HabitDetailScreen(habitId: 'habit_1'),
            ),
          ),
        );

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      },
    );

    testWidgets('HabitDetailScreen should display habit details when loaded', (
      WidgetTester tester,
    ) async {
      final testHabit = Habit(
        id: 'habit_1',
        name: 'Morning Exercise',
        description: 'Do 30 minutes of exercise',
        frequency: 'daily',
        target: 1,
        color: 0xFF4CAF50,
        icon: '🏃',
        active: true,
        createdAt: DateTime.now(),
      );
      final fakeRepository = FakeHabitRepository(habitToReturn: testHabit);

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider(
            create: (context) =>
                HabitDetailCubit(repository: fakeRepository)
                  ..loadHabitDetail('habit_1'),
            child: const HabitDetailScreen(habitId: 'habit_1'),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Morning Exercise'), findsOneWidget);
      expect(find.text('Do 30 minutes of exercise'), findsOneWidget);
    });
  });
}
