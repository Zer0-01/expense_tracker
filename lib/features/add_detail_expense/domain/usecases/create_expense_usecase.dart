import '../entities/create_expense_input.dart';
import '../repositories/add_expense_repository.dart';

class CreateExpenseUseCase {
  const CreateExpenseUseCase(this._repository);

  final AddExpenseRepository _repository;

  Future<void> call(CreateExpenseInput input) {
    return _repository.createExpense(input);
  }
}
