import '../../domain/entities/time_block.dart';

abstract class TimeBlockRepository {
  Future<List<TimeBlock>> getTimeBlocks();
  Future<List<TimeBlock>> getTimeBlocksByDate(DateTime date);
  Future<TimeBlock?> getTimeBlockById(String id);
  Future<void> createTimeBlock(TimeBlock block);
  Future<void> updateTimeBlock(TimeBlock block);
  Future<void> deleteTimeBlock(String id);
  Future<List<TimeBlock>> getConflictingBlocks(TimeBlock block);
}
