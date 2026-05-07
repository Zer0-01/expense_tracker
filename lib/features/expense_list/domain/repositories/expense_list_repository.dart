import '../entities/expense_category_filter_option.dart';
import '../entities/expense_month_filter_option.dart';
import '../entities/paginated_expense_list.dart';

abstract class ExpenseListRepository {
  Future<PaginatedExpenseList> getExpenses({
    String searchQuery = '',
    int? categoryId,
    DateTime? month,
    int page = 1,
    int limit = 20,
  });

  Future<List<ExpenseCategoryFilterOption>> getCategories();

  Future<List<ExpenseMonthFilterOption>> getExpenseMonths();
}
