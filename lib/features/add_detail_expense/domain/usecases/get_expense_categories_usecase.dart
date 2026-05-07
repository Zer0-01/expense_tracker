import '../entities/expense_category_option.dart';
import '../repositories/add_expense_repository.dart';

class GetExpenseCategoriesUseCase {
  const GetExpenseCategoriesUseCase(this._repository);

  final AddExpenseRepository _repository;

  Future<List<ExpenseCategoryOption>> call() {
    return _repository.getCategories();
  }
}
