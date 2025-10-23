import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:pushscroll_app/main.dart';
import 'package:pushscroll_app/lib/presentation/providers/user_provider.dart';
import 'package:pushscroll_app/lib/presentation/providers/time_bank_provider.dart';
import 'package:pushscroll_app/lib/presentation/providers/exercise_provider.dart';
import 'package:pushscroll_app/lib/presentation/screens/dashboard/dashboard_screen.dart';
import 'package:pushscroll_app/lib/presentation/screens/exercise/exercise_selection_screen.dart';

void main() {
  group('Pushscroll App Widget Tests', () {
    testWidgets('App starts and shows onboarding or dashboard', (WidgetTester tester) async {
      // Build our app and trigger a frame
      await tester.pumpWidget(const MyApp());

      // Verify that the app starts without crashing
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('Dashboard screen displays correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => UserProvider()),
            ChangeNotifierProvider(create: (_) => TimeBankProvider()),
            ChangeNotifierProvider(create: (_) => ExerciseProvider()),
          ],
          child: const MaterialApp(
            home: DashboardScreen(),
          ),
        ),
      );

      // Verify dashboard elements are present
      expect(find.text('Dashboard'), findsOneWidget);
      expect(find.text('Time Balance'), findsOneWidget);
      expect(find.text('Start Exercise'), findsOneWidget);
    });

    testWidgets('Exercise selection screen displays correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ExerciseSelectionScreen(),
        ),
      );

      // Verify exercise selection elements
      expect(find.text('Choose Exercise'), findsOneWidget);
      expect(find.text('Push-ups'), findsOneWidget);
      expect(find.text('Squats'), findsOneWidget);
    });

    testWidgets('Time bank provider works correctly', (WidgetTester tester) async {
      final timeBankProvider = TimeBankProvider();
      
      // Test initial state
      expect(timeBankProvider.currentBalance, equals(0));
      expect(timeBankProvider.isLoading, isFalse);
      
      // Test earning time
      await timeBankProvider.earnTime(
        minutes: 10,
        source: 'test',
        description: 'Test earning',
      );
      
      expect(timeBankProvider.currentBalance, equals(10));
    });

    testWidgets('User provider works correctly', (WidgetTester tester) async {
      final userProvider = UserProvider();
      
      // Test initial state
      expect(userProvider.user, isNull);
      expect(userProvider.isLoading, isFalse);
      
      // Test login
      await userProvider.login('test@example.com', 'password');
      
      expect(userProvider.user, isNotNull);
      expect(userProvider.user?.email, equals('test@example.com'));
    });

    testWidgets('Exercise provider works correctly', (WidgetTester tester) async {
      final exerciseProvider = ExerciseProvider();
      
      // Test initial state
      expect(exerciseProvider.exerciseHistory, isEmpty);
      expect(exerciseProvider.isLoading, isFalse);
      
      // Test starting exercise
      await exerciseProvider.startExercise(ExerciseType.pushups);
      
      expect(exerciseProvider.currentSession, isNotNull);
      expect(exerciseProvider.currentSession?.exerciseType, equals(ExerciseType.pushups));
    });
  });

  group('Navigation Tests', () {
    testWidgets('Dashboard navigation works', (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => UserProvider()),
            ChangeNotifierProvider(create: (_) => TimeBankProvider()),
            ChangeNotifierProvider(create: (_) => ExerciseProvider()),
          ],
          child: const MaterialApp(
            home: DashboardScreen(),
          ),
        ),
      );

      // Tap the exercise FAB
      await tester.tap(find.text('Start Exercise'));
      await tester.pumpAndSettle();

      // Verify navigation to exercise selection
      expect(find.text('Choose Exercise'), findsOneWidget);
    });
  });

  group('Provider Integration Tests', () {
    testWidgets('Time bank integration with exercise works', (WidgetTester tester) async {
      final timeBankProvider = TimeBankProvider();
      final exerciseProvider = ExerciseProvider();
      
      // Start an exercise session
      await exerciseProvider.startExercise(ExerciseType.pushups);
      final session = exerciseProvider.currentSession!;
      
      // Simulate completing reps
      await timeBankProvider.earnTimeFromExercise(
        session: session,
        repsCompleted: 10,
      );
      
      // Verify time was earned
      expect(timeBankProvider.currentBalance, equals(10)); // 10 reps * 1 minute per rep
      expect(timeBankProvider.totalRepsToday, equals(10));
    });
  });
}