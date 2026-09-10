import 'package:bloc/bloc.dart';
import '../../domain/usecases/schedule_usecases.dart';
import 'daily_schedule_event.dart';
import 'daily_schedule_state.dart';

class DailyScheduleBloc extends Bloc<DailyScheduleEvent, DailyScheduleState> {
  final GetDailySchedule getDailySchedule;
  final AddTaskToSchedule addTaskToSchedule;
  final RemoveFromSchedule removeFromSchedule;
  final MarkScheduleComplete markScheduleComplete;
  final CheckScheduleConflicts checkScheduleConflicts;

  DailyScheduleBloc({
    required this.getDailySchedule,
    required this.addTaskToSchedule,
    required this.removeFromSchedule,
    required this.markScheduleComplete,
    required this.checkScheduleConflicts,
  }) : super(const DailyScheduleInitial()) {
    on<LoadDailyScheduleEvent>(_onLoadDailySchedule);
    on<AddTaskToScheduleEvent>(_onAddTaskToSchedule);
    on<RemoveFromScheduleEvent>(_onRemoveFromSchedule);
    on<MarkScheduleCompleteEvent>(_onMarkScheduleComplete);
    on<CheckScheduleConflictEvent>(_onCheckScheduleConflict);
    on<RefreshScheduleEvent>(_onRefreshSchedule);
  }

  Future<void> _onLoadDailySchedule(
    LoadDailyScheduleEvent event,
    Emitter<DailyScheduleState> emit,
  ) async {
    emit(const DailyScheduleLoading());
    try {
      final scheduleItems = await getDailySchedule.call(event.scheduledDate);
      emit(DailyScheduleLoaded(scheduleItems, event.scheduledDate));
    } catch (e) {
      emit(DailyScheduleError(e.toString()));
    }
  }

  Future<void> _onAddTaskToSchedule(
    AddTaskToScheduleEvent event,
    Emitter<DailyScheduleState> emit,
  ) async {
    try {
      // Check for conflicts first
      final conflicts = await checkScheduleConflicts.call(
        event.scheduleItem.scheduledDate,
        event.scheduleItem.startTime,
        event.scheduleItem.endTime,
      );

      if (conflicts.isNotEmpty) {
        emit(ConflictDetected(conflicts, event.scheduleItem.scheduledDate));
        return;
      }

      await addTaskToSchedule.call(event.scheduleItem);
      final updatedScheduleItems = await getDailySchedule.call(event.scheduleItem.scheduledDate);
      emit(DailyScheduleLoaded(updatedScheduleItems, event.scheduleItem.scheduledDate));
    } catch (e) {
      emit(DailyScheduleError(e.toString()));
    }
  }

  Future<void> _onRemoveFromSchedule(
    RemoveFromScheduleEvent event,
    Emitter<DailyScheduleState> emit,
  ) async {
    try {
      final currentState = state;
      String? currentDate;
      if (currentState is DailyScheduleLoaded) {
        currentDate = currentState.scheduledDate;
      }
      await removeFromSchedule.call(event.scheduleItemId);
      if (currentDate != null) {
        final scheduleItems = await getDailySchedule.call(currentDate);
        emit(DailyScheduleLoaded(scheduleItems, currentDate));
      }
    } catch (e) {
      emit(DailyScheduleError(e.toString()));
    }
  }

  Future<void> _onMarkScheduleComplete(
    MarkScheduleCompleteEvent event,
    Emitter<DailyScheduleState> emit,
  ) async {
    try {
      final currentState = state;
      String? currentDate;
      if (currentState is DailyScheduleLoaded) {
        currentDate = currentState.scheduledDate;
      }
      await markScheduleComplete.call(event.scheduleItemId, event.completed);
      if (currentDate != null) {
        final scheduleItems = await getDailySchedule.call(currentDate);
        emit(DailyScheduleLoaded(scheduleItems, currentDate));
      }
    } catch (e) {
      emit(DailyScheduleError(e.toString()));
    }
  }

  Future<void> _onCheckScheduleConflict(
    CheckScheduleConflictEvent event,
    Emitter<DailyScheduleState> emit,
  ) async {
    try {
      final conflicts = await checkScheduleConflicts.call(
        event.scheduledDate,
        event.startTime,
        event.endTime,
      );

      if (conflicts.isNotEmpty) {
        emit(ConflictDetected(conflicts, event.scheduledDate));
      }
    } catch (e) {
      emit(DailyScheduleError(e.toString()));
    }
  }

  Future<void> _onRefreshSchedule(
    RefreshScheduleEvent event,
    Emitter<DailyScheduleState> emit,
  ) async {
    add(LoadDailyScheduleEvent(event.scheduledDate));
  }
}
