import '../../domain/entities/time_block.dart';
import '../../domain/repositories/time_block_repository.dart';
import '../dao/time_block_dao.dart';

class TimeBlockRepositoryImpl implements TimeBlockRepository {
  final TimeBlockDao timeBlockDao;

  TimeBlockRepositoryImpl(this.timeBlockDao);

  @override
  Future<List<TimeBlock>> getTimeBlocks() => timeBlockDao.getAllTimeBlocks();

  @override
  Future<List<TimeBlock>> getTimeBlocksByDate(DateTime date) =>
      timeBlockDao.getTimeBlocksByDate(date);

  @override
  Future<TimeBlock?> getTimeBlockById(String id) =>
      timeBlockDao.getTimeBlockById(id);

  @override
  Future<void> createTimeBlock(TimeBlock block) =>
      timeBlockDao.insertTimeBlock(block);

  @override
  Future<void> updateTimeBlock(TimeBlock block) =>
      timeBlockDao.updateTimeBlock(block);

  @override
  Future<void> deleteTimeBlock(String id) => timeBlockDao.deleteTimeBlock(id);

  @override
  Future<List<TimeBlock>> getConflictingBlocks(TimeBlock block) =>
      timeBlockDao.getConflictingBlocks(block);
}
