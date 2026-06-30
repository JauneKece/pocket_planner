import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../theme/theme_cubit.dart';
import '../../features/tasks/data/dao/task_dao.dart';
import '../../features/tasks/data/repositories/task_repository_impl.dart';
import '../../features/tasks/domain/repositories/task_repository.dart';
import '../../features/tasks/domain/usecases/get_tasks.dart';
import '../../features/tasks/domain/usecases/create_task.dart';
import '../../features/tasks/domain/usecases/update_task.dart';
import '../../features/tasks/domain/usecases/delete_task.dart';
import '../../features/tasks/domain/usecases/complete_task.dart';
import '../../features/tasks/presentation/bloc/task_bloc.dart';
import '../../features/calendar/data/dao/time_block_dao.dart';
import '../../features/calendar/data/repositories/time_block_repository_impl.dart';
import '../../features/calendar/domain/repositories/time_block_repository.dart';
import '../../features/calendar/domain/usecases/get_time_blocks.dart';
import '../../features/calendar/domain/usecases/manage_time_blocks.dart';
import '../../features/calendar/presentation/bloc/calendar_bloc.dart';
import '../../features/pomodoro/data/dao/pomodoro_session_dao.dart';
import '../../features/pomodoro/data/repositories/pomodoro_repository_impl.dart';
import '../../features/pomodoro/domain/repositories/pomodoro_repository.dart';
import '../../features/pomodoro/domain/usecases/create_pomodoro_session.dart';
import '../../features/pomodoro/domain/usecases/get_all_pomodoro_sessions.dart';
import '../../features/pomodoro/domain/usecases/get_sessions_by_task_id.dart';
import '../../features/pomodoro/domain/usecases/update_pomodoro_session.dart';
import '../../features/pomodoro/presentation/bloc/pomodoro_bloc.dart';
import '../../features/habits/data/dao/habit_dao.dart';
import '../../features/habits/data/dao/habit_log_dao.dart';
import '../../features/habits/data/repositories/habit_repository_impl.dart';
import '../../features/habits/domain/repositories/habit_repository.dart';
import '../../features/habits/domain/usecases/get_active_habits.dart';
import '../../features/habits/domain/usecases/create_habit.dart';
import '../../features/habits/domain/usecases/update_habit.dart';
import '../../features/habits/domain/usecases/delete_habit.dart';
import '../../features/habits/domain/usecases/log_habit_completion.dart';
import '../../features/habits/domain/usecases/get_habit_streak.dart';
import '../../features/habits/presentation/bloc/habit_bloc.dart';
import '../../features/habits/presentation/bloc/habit_detail_cubit.dart';
import '../../features/stats/data/dao/stats_dao.dart';
import '../../features/stats/data/repositories/stats_repository_impl.dart';
import '../../features/stats/domain/repositories/stats_repository.dart';
import '../../features/stats/domain/usecases/get_task_stats.dart';
import '../../features/stats/domain/usecases/get_pomodoro_stats.dart';
import '../../features/stats/domain/usecases/get_habit_stats.dart';
import '../../features/stats/presentation/bloc/stats_bloc.dart';
import '../../features/categories/data/dao/category_dao.dart';
import '../../features/categories/data/repositories/category_repository_impl.dart';
import '../../features/categories/domain/repositories/category_repository.dart';
import '../../features/categories/domain/usecases/category_usecases.dart';
import '../../features/categories/presentation/bloc/category_bloc.dart';
import '../../features/tasks/data/dao/recurrence_rule_dao.dart';
import '../../features/tasks/data/repositories/recurrence_repository_impl.dart';
import '../../features/tasks/domain/repositories/recurrence_repository.dart';
import '../../features/tasks/domain/usecases/create_recurrence_rule.dart';
import '../../features/tasks/domain/usecases/generate_next_occurrence.dart';
import '../../features/tasks/domain/usecases/get_sub_tasks.dart';
import '../../features/schedule/data/dao/daily_schedule_dao.dart';
import '../../features/schedule/data/repositories/daily_schedule_repository_impl.dart';
import '../../features/schedule/domain/repositories/daily_schedule_repository.dart';
import '../../features/schedule/domain/usecases/schedule_usecases.dart';
import '../../features/schedule/presentation/bloc/daily_schedule_bloc.dart';

final getIt = GetIt.instance;

/// Setup all dependencies with proper error handling and async safety
Future<void> setupDependencies() async {
  try {
    // ============= INITIALIZE CORE DEPENDENCIES (Parallel) =============

    // Initialize database first (single instance)
    final db = DatabaseHelper();
    getIt.registerSingleton<DatabaseHelper>(db);

    // Pre-initialize database connection to avoid race conditions
    late Database database;
    try {
      database = await db.database;
      // Register database instance for DAOs that need it
      getIt.registerSingleton<Database>(database);
    } catch (e) {
      print('❌ Database initialization failed: $e');
      rethrow;
    }

    // Shared Preferences - Initialize in parallel with DB
    late SharedPreferences prefs;
    try {
      prefs = await SharedPreferences.getInstance();
      getIt.registerSingleton<SharedPreferences>(prefs);
    } catch (e) {
      print('❌ SharedPreferences initialization failed: $e');
      rethrow;
    }

    // Task DAOs & Repositories
    getIt.registerSingleton<TaskDao>(TaskDao(getIt<DatabaseHelper>()));

    getIt.registerSingleton<TaskRepository>(
      TaskRepositoryImpl(getIt<TaskDao>()),
    );

    // Task Use Cases
    getIt.registerSingleton<GetTasks>(GetTasks(getIt<TaskRepository>()));
    getIt.registerSingleton<CreateTask>(CreateTask(getIt<TaskRepository>()));
    getIt.registerSingleton<UpdateTask>(UpdateTask(getIt<TaskRepository>()));
    getIt.registerSingleton<DeleteTask>(DeleteTask(getIt<TaskRepository>()));
    getIt.registerSingleton<CompleteTask>(
      CompleteTask(getIt<TaskRepository>()),
    );

    // Task BLoC
    getIt.registerSingleton<TaskBloc>(
      TaskBloc(
        getTasks: getIt<GetTasks>(),
        createTask: getIt<CreateTask>(),
        updateTask: getIt<UpdateTask>(),
        deleteTask: getIt<DeleteTask>(),
        completeTask: getIt<CompleteTask>(),
      ),
    );

    // TimeBlock DAOs & Repositories
    getIt.registerSingleton<TimeBlockDao>(
      TimeBlockDao(getIt<DatabaseHelper>()),
    );

    getIt.registerSingleton<TimeBlockRepository>(
      TimeBlockRepositoryImpl(getIt<TimeBlockDao>()),
    );

    // TimeBlock Use Cases
    getIt.registerSingleton<GetTimeBlocks>(
      GetTimeBlocks(getIt<TimeBlockRepository>()),
    );
    getIt.registerSingleton<GetTimeBlocksByDate>(
      GetTimeBlocksByDate(getIt<TimeBlockRepository>()),
    );
    getIt.registerSingleton<CreateTimeBlock>(
      CreateTimeBlock(getIt<TimeBlockRepository>()),
    );
    getIt.registerSingleton<UpdateTimeBlock>(
      UpdateTimeBlock(getIt<TimeBlockRepository>()),
    );
    getIt.registerSingleton<DeleteTimeBlock>(
      DeleteTimeBlock(getIt<TimeBlockRepository>()),
    );
    getIt.registerSingleton<GetConflictingBlocks>(
      GetConflictingBlocks(getIt<TimeBlockRepository>()),
    );

    // Calendar BLoC
    getIt.registerSingleton<CalendarBloc>(
      CalendarBloc(
        getTimeBlocks: getIt<GetTimeBlocks>(),
        getTimeBlocksByDate: getIt<GetTimeBlocksByDate>(),
        createTimeBlock: getIt<CreateTimeBlock>(),
        updateTimeBlock: getIt<UpdateTimeBlock>(),
        deleteTimeBlock: getIt<DeleteTimeBlock>(),
        getConflictingBlocks: getIt<GetConflictingBlocks>(),
      ),
    );

    // Pomodoro DAOs & Repositories
    getIt.registerSingleton<PomodoroSessionDao>(
      PomodoroSessionDao(getIt<DatabaseHelper>()),
    );

    getIt.registerSingleton<PomodoroRepository>(
      PomodoroRepositoryImpl(getIt<PomodoroSessionDao>()),
    );

    // Pomodoro Use Cases
    getIt.registerSingleton<CreatePomodoroSession>(
      CreatePomodoroSession(getIt<PomodoroRepository>()),
    );
    getIt.registerSingleton<GetAllPomodoroSessions>(
      GetAllPomodoroSessions(getIt<PomodoroRepository>()),
    );
    getIt.registerSingleton<GetSessionsByTaskId>(
      GetSessionsByTaskId(getIt<PomodoroRepository>()),
    );
    getIt.registerSingleton<UpdatePomodoroSession>(
      UpdatePomodoroSession(getIt<PomodoroRepository>()),
    );

    // Pomodoro BLoC
    getIt.registerSingleton<PomodoroBloc>(
      PomodoroBloc(
        repository: getIt<PomodoroRepository>(),
        createSessionUseCase: getIt<CreatePomodoroSession>(),
        getAllSessionsUseCase: getIt<GetAllPomodoroSessions>(),
        getSessionsByTaskIdUseCase: getIt<GetSessionsByTaskId>(),
        updateSessionUseCase: getIt<UpdatePomodoroSession>(),
      ),
    );

    // Habit DAOs & Repositories
    getIt.registerSingleton<HabitDao>(HabitDao(getIt<DatabaseHelper>()));
    getIt.registerSingleton<HabitLogDao>(HabitLogDao(getIt<DatabaseHelper>()));

    getIt.registerSingleton<HabitRepository>(
      HabitRepositoryImpl(
        habitDao: getIt<HabitDao>(),
        habitLogDao: getIt<HabitLogDao>(),
      ),
    );

    // Habit Use Cases
    getIt.registerSingleton<GetActiveHabits>(
      GetActiveHabits(getIt<HabitRepository>()),
    );
    getIt.registerSingleton<CreateHabit>(CreateHabit(getIt<HabitRepository>()));
    getIt.registerSingleton<UpdateHabit>(UpdateHabit(getIt<HabitRepository>()));
    getIt.registerSingleton<DeleteHabit>(DeleteHabit(getIt<HabitRepository>()));
    getIt.registerSingleton<LogHabitCompletion>(
      LogHabitCompletion(getIt<HabitRepository>()),
    );
    getIt.registerSingleton<GetHabitStreak>(
      GetHabitStreak(getIt<HabitRepository>()),
    );

    // Habit BLoC
    getIt.registerSingleton<HabitBloc>(
      HabitBloc(
        getActiveHabits: getIt<GetActiveHabits>(),
        createHabit: getIt<CreateHabit>(),
        updateHabit: getIt<UpdateHabit>(),
        deleteHabit: getIt<DeleteHabit>(),
        logHabitCompletion: getIt<LogHabitCompletion>(),
        getHabitStreak: getIt<GetHabitStreak>(),
      ),
    );

    // Habit Detail Cubit
    getIt.registerSingleton<HabitDetailCubit>(
      HabitDetailCubit(repository: getIt<HabitRepository>()),
    );

    // Stats DAOs & Repositories
    getIt.registerSingleton<StatsDao>(StatsDao(getIt<DatabaseHelper>()));

    getIt.registerSingleton<StatsRepository>(
      StatsRepositoryImpl(getIt<StatsDao>()),
    );

    // Stats Use Cases
    getIt.registerSingleton<GetTaskStats>(
      GetTaskStats(getIt<StatsRepository>()),
    );
    getIt.registerSingleton<GetPomodoroStats>(
      GetPomodoroStats(getIt<StatsRepository>()),
    );
    getIt.registerSingleton<GetHabitStats>(
      GetHabitStats(getIt<StatsRepository>()),
    );

    // Stats BLoC
    getIt.registerSingleton<StatsBloc>(
      StatsBloc(
        getTaskStats: getIt<GetTaskStats>(),
        getPomodoroStats: getIt<GetPomodoroStats>(),
        getHabitStats: getIt<GetHabitStats>(),
      ),
    );

    // Category DAOs & Repositories
    getIt.registerSingleton<CategoryDao>(CategoryDao(getIt<DatabaseHelper>()));

    getIt.registerSingleton<CategoryRepository>(
      CategoryRepositoryImpl(getIt<CategoryDao>()),
    );

    // Category Use Cases
    getIt.registerSingleton<GetAllCategories>(
      GetAllCategories(getIt<CategoryRepository>()),
    );
    getIt.registerSingleton<GetCategoryById>(
      GetCategoryById(getIt<CategoryRepository>()),
    );
    getIt.registerSingleton<CreateCategory>(
      CreateCategory(getIt<CategoryRepository>()),
    );
    getIt.registerSingleton<UpdateCategory>(
      UpdateCategory(getIt<CategoryRepository>()),
    );
    getIt.registerSingleton<DeleteCategory>(
      DeleteCategory(getIt<CategoryRepository>()),
    );

    // Category BLoC
    getIt.registerSingleton<CategoryBloc>(
      CategoryBloc(
        getAllCategories: getIt<GetAllCategories>(),
        createCategory: getIt<CreateCategory>(),
        updateCategory: getIt<UpdateCategory>(),
        deleteCategory: getIt<DeleteCategory>(),
      ),
    );

    // Recurrence DAOs & Repositories (Phase 3.1)
    getIt.registerSingleton<RecurrenceRuleDao>(
      RecurrenceRuleDao(getIt<Database>()),
    );

    getIt.registerSingleton<RecurrenceRepository>(
      RecurrenceRepositoryImpl(
        recurrenceRuleDao: getIt<RecurrenceRuleDao>(),
        taskDao: getIt<TaskDao>(),
      ),
    );

    // Recurrence Use Cases (Phase 3.1)
    getIt.registerSingleton<CreateRecurrenceRuleUseCase>(
      CreateRecurrenceRuleUseCase(getIt<RecurrenceRepository>()),
    );
    getIt.registerSingleton<GenerateNextOccurrenceUseCase>(
      GenerateNextOccurrenceUseCase(getIt<RecurrenceRepository>()),
    );
    getIt.registerSingleton<GetSubTasksUseCase>(
      GetSubTasksUseCase(getIt<TaskRepository>()),
    );

    // Daily Schedule DAOs & Repositories (Phase 2.4)
    getIt.registerSingleton<DailyScheduleDao>(
      DailyScheduleDao(getIt<Database>()),
    );

    getIt.registerSingleton<DailyScheduleRepository>(
      DailyScheduleRepositoryImpl(
        dailyScheduleDao: getIt<DailyScheduleDao>(),
        timeBlockRepository: getIt<TimeBlockRepository>(),
      ),
    );

    // Daily Schedule Use Cases (Phase 2.4)
    getIt.registerSingleton<GetDailySchedule>(
      GetDailySchedule(getIt<DailyScheduleRepository>()),
    );
    getIt.registerSingleton<AddTaskToSchedule>(
      AddTaskToSchedule(getIt<DailyScheduleRepository>()),
    );
    getIt.registerSingleton<RemoveFromSchedule>(
      RemoveFromSchedule(getIt<DailyScheduleRepository>()),
    );
    getIt.registerSingleton<MarkScheduleComplete>(
      MarkScheduleComplete(getIt<DailyScheduleRepository>()),
    );
    getIt.registerSingleton<CheckScheduleConflicts>(
      CheckScheduleConflicts(getIt<DailyScheduleRepository>()),
    );

    // Daily Schedule BLoC (Phase 2.4)
    getIt.registerSingleton<DailyScheduleBloc>(
      DailyScheduleBloc(
        getDailySchedule: getIt<GetDailySchedule>(),
        addTaskToSchedule: getIt<AddTaskToSchedule>(),
        removeFromSchedule: getIt<RemoveFromSchedule>(),
        markScheduleComplete: getIt<MarkScheduleComplete>(),
        checkScheduleConflicts: getIt<CheckScheduleConflicts>(),
      ),
    );

    // Theme Cubit (Phase 3.2)
    getIt.registerSingleton<ThemeCubit>(ThemeCubit(getIt<SharedPreferences>()));

    print('✅ All dependencies initialized successfully');
  } catch (e, stackTrace) {
    print('❌ Dependency initialization failed: $e');
    print('Stack trace: $stackTrace');
    rethrow;
  }
}
