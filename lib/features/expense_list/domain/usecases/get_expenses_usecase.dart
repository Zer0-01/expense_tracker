import '../entities/paginated_expense_list.dart';
import '../repositories/expense_list_repository.dart';

class GetExpensesUseCase {
  const GetExpensesUseCase(this._repository);

  final ExpenseListRepository _repository;

  Future<PaginatedExpenseList> call({
    String searchQuery = '',
    int? categoryId,
    DateTime? month,
    int page = 1,
    int limit = 20,
  }) {
    return _repository.getExpenses(
      searchQuery: searchQuery,
      categoryId: categoryId,
      month: month,
      page: page,
      limit: limit,
    );
  }
}
