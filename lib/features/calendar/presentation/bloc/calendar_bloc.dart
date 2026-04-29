import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/time_block.dart';
import '../../domain/usecases/get_time_blocks.dart';
import '../../domain/usecases/manage_time_blocks.dart';

part 'calendar_event.dart';
part 'calendar_state.dart';

class CalendarBloc extends Bloc<CalendarEvent, CalendarState> {
  final GetTimeBlocks getTimeBlocks;
  final GetTimeBlocksByDate getTimeBlocksByDate;
  final CreateTimeBlock createTimeBlock;
  final UpdateTimeBlock updateTimeBlock;
  final DeleteTimeBlock deleteTimeBlock;
  final GetConflictingBlocks getConflictingBlocks;

  CalendarBloc({
    required this.getTimeBlocks,
    required this.getTimeBlocksByDate,
    required this.createTimeBlock,
    required this.updateTimeBlock,
    required this.deleteTimeBlock,
    required this.getConflictingBlocks,
  }) : super(CalendarInitial()) {
    on<LoadTimeBlocksEvent>(_onLoadTimeBlocks);
    on<LoadTimeBlocksByDateEvent>(_onLoadTimeBlocksByDate);
    on<CreateTimeBlockEvent>(_onCreateTimeBlock);
    on<UpdateTimeBlockEvent>(_onUpdateTimeBlock);
    on<DeleteTimeBlockEvent>(_onDeleteTimeBlock);
    on<ChangeSelectedDateEvent>(_onChangeSelectedDate);
    on<RefreshTimeBlocksEvent>(_onRefreshTimeBlocks);
  }

  Future<void> _onLoadTimeBlocks(
    LoadTimeBlocksEvent event,
    Emitter<CalendarState> emit,
  ) async {
    emit(CalendarLoading());
    try {
      final blocks = await getTimeBlocks.call();
      emit(TimeBlocksLoaded(blocks, DateTime.now()));
    } catch (e) {
      emit(CalendarError(e.toString()));
    }
  }

  Future<void> _onLoadTimeBlocksByDate(
    LoadTimeBlocksByDateEvent event,
    Emitter<CalendarState> emit,
  ) async {
    emit(CalendarLoading());
    try {
      final blocks = await getTimeBlocksByDate.call(event.date);
      emit(TimeBlocksLoaded(blocks, event.date));
    } catch (e) {
      emit(CalendarError(e.toString()));
    }
  }

  Future<void> _onCreateTimeBlock(
    CreateTimeBlockEvent event,
    Emitter<CalendarState> emit,
  ) async {
    try {
      // Check for conflicts
      final conflicts = await getConflictingBlocks.call(event.block);
      if (conflicts.isNotEmpty) {
        emit(ConflictDetected(event.block, conflicts));
        return;
      }

      await createTimeBlock.call(event.block);
      emit(TimeBlockCreated(event.block));
      add(RefreshTimeBlocksEvent());
    } catch (e) {
      emit(CalendarError(e.toString()));
    }
  }

  Future<void> _onUpdateTimeBlock(
    UpdateTimeBlockEvent event,
    Emitter<CalendarState> emit,
  ) async {
    try {
      final conflicts = await getConflictingBlocks.call(event.block);
      if (conflicts.isNotEmpty) {
        emit(ConflictDetected(event.block, conflicts));
        return;
      }

      await updateTimeBlock.call(event.block);
      emit(TimeBlockUpdated(event.block));
      add(RefreshTimeBlocksEvent());
    } catch (e) {
      emit(CalendarError(e.toString()));
    }
  }

  Future<void> _onDeleteTimeBlock(
    DeleteTimeBlockEvent event,
    Emitter<CalendarState> emit,
  ) async {
    try {
      await deleteTimeBlock.call(event.blockId);
      emit(TimeBlockDeleted(event.blockId));
      add(RefreshTimeBlocksEvent());
    } catch (e) {
      emit(CalendarError(e.toString()));
    }
  }

  Future<void> _onChangeSelectedDate(
    ChangeSelectedDateEvent event,
    Emitter<CalendarState> emit,
  ) async {
    add(LoadTimeBlocksByDateEvent(event.date));
  }

  Future<void> _onRefreshTimeBlocks(
    RefreshTimeBlocksEvent event,
    Emitter<CalendarState> emit,
  ) async {
    if (state is TimeBlocksLoaded) {
      final currentState = state as TimeBlocksLoaded;
      add(LoadTimeBlocksByDateEvent(currentState.selectedDate));
    }
  }
}
