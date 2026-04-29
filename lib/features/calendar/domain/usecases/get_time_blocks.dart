import '../../domain/entities/time_block.dart';
import '../../domain/repositories/time_block_repository.dart';

class GetTimeBlocks {
  final TimeBlockRepository repository;

  GetTimeBlocks(this.repository);

  Future<List<TimeBlock>> call() => repository.getTimeBlocks();
}

class GetTimeBlocksByDate {
  final TimeBlockRepository repository;

  GetTimeBlocksByDate(this.repository);

  Future<List<TimeBlock>> call(DateTime date) =>
      repository.getTimeBlocksByDate(date);
}

class GetTimeBlockById {
  final TimeBlockRepository repository;

  GetTimeBlockById(this.repository);

  Future<TimeBlock?> call(String id) => repository.getTimeBlockById(id);
}
