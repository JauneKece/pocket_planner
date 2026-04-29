import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:pocket_planner/features/habits/domain/entities/habit.dart';
import 'package:pocket_planner/features/habits/presentation/bloc/habit_detail_cubit.dart';
import 'package:pocket_planner/features/habits/presentation/screens/habit_detail_screen.dart';
import 'package:pocket_planner/features/habits/domain/repositories/habit_repository.dart';

class MockHabitRepository extends Mock implements HabitRepository {}

void main() {
  group('HabitDetailScreen Widget Tests', () {
    late MockHabitRepository mockRepository;

    setUp(() {
      mockRepository = MockHabitRepository();
    });

    testWidgets(
      'HabitDetailScreen should display loading indicator initially',
      (WidgetTester tester) async {
        when(
          mockRepository.getHabitById('habit_1'),
        ).thenAnswer((_) async => null);

        await tester.pumpWidget(
          MaterialApp(
            home: BlocProvider(
              create: (context) => HabitDetailCubit(repository: mockRepository),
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

      when(
        mockRepository.getHabitById('habit_1'),
      ).thenAnswer((_) async => testHabit);
      when(mockRepository.getHabitLogs('habit_1')).thenAnswer((_) async => []);
      when(mockRepository.getHabitStreak('habit_1')).thenAnswer((_) async => 5);
      when(
        mockRepository.getCompletionRate('habit_1', 30),
      ).thenAnswer((_) async => 20);

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider(
            create: (context) =>
                HabitDetailCubit(repository: mockRepository)
                  ..loadHabitDetail('habit_1'),
            child: const HabitDetailScreen(habitId: 'habit_1'),
          ),
        ),
      );

      // Wait for async operations
      await tester.pumpAndSettle();

      expect(find.text('Morning Exercise'), findsOneWidget);
      expect(find.text('Do 30 minutes of exercise'), findsOneWidget);
      expect(find.text('5 days'), findsOneWidget);
    });

    testWidgets('HabitDetailScreen should display AppBar with title', (
      WidgetTester tester,
    ) async {
      when(
        mockRepository.getHabitById('habit_1'),
      ).thenAnswer((_) async => null);

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider(
            create: (context) => HabitDetailCubit(repository: mockRepository),
            child: const HabitDetailScreen(habitId: 'habit_1'),
          ),
        ),
      );

      expect(find.text('Habit Details'), findsOneWidget);
    });

    testWidgets('HabitDetailScreen should display frequency info', (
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

      when(
        mockRepository.getHabitById('habit_1'),
      ).thenAnswer((_) async => testHabit);
      when(mockRepository.getHabitLogs('habit_1')).thenAnswer((_) async => []);
      when(mockRepository.getHabitStreak('habit_1')).thenAnswer((_) async => 0);
      when(
        mockRepository.getCompletionRate('habit_1', 30),
      ).thenAnswer((_) async => 0);

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider(
            create: (context) =>
                HabitDetailCubit(repository: mockRepository)
                  ..loadHabitDetail('habit_1'),
            child: const HabitDetailScreen(habitId: 'habit_1'),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('DAILY'), findsOneWidget);
    });
  });
}
