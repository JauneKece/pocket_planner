import '../entities/recurrence_rule.dart';
import '../repositories/recurrence_repository.dart';

class CreateRecurrenceRuleUseCase {
  final RecurrenceRepository repository;

  CreateRecurrenceRuleUseCase(this.repository);

  Future<void> call(RecurrenceRule rule) async {
    await repository.createRecurrenceRule(rule);
  }
}
