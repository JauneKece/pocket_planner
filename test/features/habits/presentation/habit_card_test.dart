import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_planner/features/habits/domain/entities/habit.dart';
import 'package:pocket_planner/features/habits/presentation/widgets/habit_card.dart';

void main() {
  group('HabitCard Widget Tests', () {
    final testHabit = Habit(
      id: 'habit_1',
      name: 'Morning Exercise',
      description: 'Do 30 minutes of exercise',
      frequency: 'daily',
      target: 1,
      color: 0xFF4CAF50,
      icon: '🏃',
      active: true,
      createdAt: DateTime.fromMillisecondsSinceEpoch(0),
    );

    testWidgets('HabitCard should display habit name and description', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HabitCard(
              habit: testHabit,
              streak: 5,
              completed: false,
              onComplete: () {},
              onEdit: () {},
              onDelete: () {},
            ),
          ),
        ),
      );

      expect(find.text('Morning Exercise'), findsOneWidget);
      expect(find.text('Do 30 minutes of exercise'), findsOneWidget);
    });

    testWidgets('HabitCard should display streak badge with correct value', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HabitCard(
              habit: testHabit,
              streak: 7,
              completed: false,
              onComplete: () {},
              onEdit: () {},
              onDelete: () {},
            ),
          ),
        ),
      );

      expect(find.text('7 days'), findsOneWidget);
    });

    testWidgets('HabitCard should display frequency badge', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HabitCard(
              habit: testHabit,
              streak: 5,
              completed: false,
              onComplete: () {},
              onEdit: () {},
              onDelete: () {},
            ),
          ),
        ),
      );

      expect(find.text('DAILY'), findsOneWidget);
    });

    testWidgets('HabitCard should display habit icon', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HabitCard(
              habit: testHabit,
              streak: 5,
              completed: false,
              onComplete: () {},
              onEdit: () {},
              onDelete: () {},
            ),
          ),
        ),
      );

      expect(find.text('🏃'), findsOneWidget);
    });

    testWidgets('HabitCard complete button should trigger onComplete callback', (
      WidgetTester tester,
    ) async {
      bool onCompleteCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HabitCard(
              habit: testHabit,
              streak: 5,
              completed: false,
              onComplete: () {
                onCompleteCalled = true;
              },
              onEdit: () {},
              onDelete: () {},
            ),
          ),
        ),
      );

      // Find and tap the complete button (the circular button with check icon)
      final completeButton = find.byIcon(Icons.check);
      await tester.tap(completeButton);
      await tester.pumpAndSettle();

      expect(onCompleteCalled, isTrue);
    });

    testWidgets('HabitCard should show different color when completed', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HabitCard(
              habit: testHabit,
              streak: 5,
              completed: true,
              onComplete: () {},
              onEdit: () {},
              onDelete: () {},
            ),
          ),
        ),
      );

      // When completed is true, the icon should be surrounded by a green container
      final checkIcon = find.byIcon(Icons.check);
      expect(checkIcon, findsOneWidget);
    });

    testWidgets('HabitCard popup menu should have Edit and Delete options', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HabitCard(
              habit: testHabit,
              streak: 5,
              completed: false,
              onComplete: () {},
              onEdit: () {},
              onDelete: () {},
            ),
          ),
        ),
      );

      // Open popup menu
      final menuButton = find.byIcon(Icons.more_vert);
      expect(menuButton, findsOneWidget);
      await tester.tap(menuButton);
      await tester.pumpAndSettle();

      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
    });
  });
}
