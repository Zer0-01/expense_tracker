import '../entities/expense_category_filter_option.dart';
import '../repositories/expense_list_repository.dart';

class GetExpenseListCategoriesUseCase {
  const GetExpenseListCategoriesUseCase(this._repository);

  final ExpenseListRepository _repository;

  Future<List<ExpenseCategoryFilterOption>> call() {
    return _repository.getCategories();
  }
}
