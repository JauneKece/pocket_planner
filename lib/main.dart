import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_home.dart';
import 'core/di/injection.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'shared/services/notification_service.dart';
import 'features/tasks/presentation/bloc/task_bloc.dart';
import 'features/calendar/presentation/bloc/calendar_bloc.dart';
import 'features/pomodoro/presentation/bloc/pomodoro_bloc.dart';
import 'features/habits/presentation/bloc/habit_bloc.dart';
import 'features/stats/presentation/bloc/stats_bloc.dart';
import 'features/categories/presentation/bloc/category_bloc.dart';
import 'features/schedule/presentation/bloc/daily_schedule_bloc.dart';
import 'features/onboarding/presentation/screens/onboarding_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDependencies();

  // Initialize notification service & request permissions on first launch
  final notificationService = NotificationService();
  await notificationService.initializeNotifications();
  await notificationService.requestPermissions();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<TaskBloc>(create: (context) => getIt<TaskBloc>()),
        BlocProvider<CalendarBloc>(create: (context) => getIt<CalendarBloc>()),
        BlocProvider<PomodoroBloc>(create: (context) => getIt<PomodoroBloc>()),
        BlocProvider<HabitBloc>(create: (context) => getIt<HabitBloc>()),
        BlocProvider<StatsBloc>(create: (context) => getIt<StatsBloc>()),
        BlocProvider<CategoryBloc>(create: (context) => getIt<CategoryBloc>()),
        BlocProvider<DailyScheduleBloc>(
          create: (context) => getIt<DailyScheduleBloc>(),
        ),
        // Use singleton from getIt instead of creating new instance (Race condition fix)
        BlocProvider<ThemeCubit>(create: (context) => getIt<ThemeCubit>()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) {
          final themeMode = themeState is ThemeLoaded
              ? themeState.themeMode
              : ThemeMode.system;

          return MaterialApp(
            title: 'Pocket Planner',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            home: const _HomeWrapper(),
          );
        },
      ),
    );
  }
}

/// Wrapper to handle onboarding check
class _HomeWrapper extends StatefulWidget {
  const _HomeWrapper();

  @override
  State<_HomeWrapper> createState() => _HomeWrapperState();
}

class _HomeWrapperState extends State<_HomeWrapper> {
  late Future<bool> _onboardingCheckFuture;

  @override
  void initState() {
    super.initState();
    _onboardingCheckFuture = _checkOnboarding();
  }

  Future<bool> _checkOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('onboarding_complete') ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _onboardingCheckFuture,
      builder: (context, snapshot) {
        // Handle loading state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Initializing app...'),
                ],
              ),
            ),
          );
        }

        // Handle error state
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 48),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _onboardingCheckFuture = _checkOnboarding();
                      });
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        // Show home screen if onboarding completed
        if (snapshot.data ?? false) {
          return const HomeScreen();
        } else {
          // Show onboarding screen
          return OnboardingScreen(
            onComplete: () {
              setState(() {
                _onboardingCheckFuture = _checkOnboarding();
              });
            },
          );
        }
      },
    );
  }
}
