import '../../domain/entities/time_block.dart';
import '../../domain/repositories/time_block_repository.dart';

class CreateTimeBlock {
  final TimeBlockRepository repository;

  CreateTimeBlock(this.repository);

  Future<void> call(TimeBlock block) => repository.createTimeBlock(block);
}

class UpdateTimeBlock {
  final TimeBlockRepository repository;

  UpdateTimeBlock(this.repository);

  Future<void> call(TimeBlock block) => repository.updateTimeBlock(block);
}

class DeleteTimeBlock {
  final TimeBlockRepository repository;

  DeleteTimeBlock(this.repository);

  Future<void> call(String id) => repository.deleteTimeBlock(id);
}

class GetConflictingBlocks {
  final TimeBlockRepository repository;

  GetConflictingBlocks(this.repository);

  Future<List<TimeBlock>> call(TimeBlock block) =>
      repository.getConflictingBlocks(block);
}
