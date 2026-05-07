import '../../../../core/database/app_database.dart';
import '../../domain/entities/expense_category_filter_option.dart';
import '../../domain/entities/expense_list_item.dart';
import '../../domain/entities/expense_month_filter_option.dart';
import '../../domain/entities/paginated_expense_list.dart';
import '../../domain/repositories/expense_list_repository.dart';
import '../datasources/expense_list_local_datasource.dart';

class ExpenseListRepositoryImpl implements ExpenseListRepository {
  const ExpenseListRepositoryImpl(this._localDataSource);

  final ExpenseListLocalDataSource _localDataSource;

  @override
  Future<List<ExpenseCategoryFilterOption>> getCategories() async {
    final categories = await _localDataSource.getCategories();

    return categories
        .map(
          (category) =>
              ExpenseCategoryFilterOption(id: category.id, name: category.name),
        )
        .toList();
  }

  @override
  Future<PaginatedExpenseList> getExpenses({
    String searchQuery = '',
    int? categoryId,
    DateTime? month,
    int page = 1,
    int limit = 20,
  }) async {
    final expenses = await _localDataSource.getExpenses(
      searchQuery: searchQuery,
      categoryId: categoryId,
      month: month,
      page: page,
      limit: limit,
    );
    final total = await _localDataSource.getExpensesTotal(
      searchQuery: searchQuery,
      categoryId: categoryId,
      month: month,
    );

    return PaginatedExpenseList(
      items:
          expenses.map((expense) {
            return ExpenseListItem(
              title: expense.expense.title,
              category: _buildCategoryLabel(expense.category),
              amount: expense.expense.amountInCents / 100,
              occurredOn: expense.expense.occurredOn,
              note: expense.expense.note,
            );
          }).toList(),
      total: total,
      page: page,
      limit: limit,
    );
  }

  @override
  Future<List<ExpenseMonthFilterOption>> getExpenseMonths() async {
    final months = await _localDataSource.getExpenseMonths();

    return months
        .map(
          (month) => ExpenseMonthFilterOption(
            monthStart: month,
            label: _buildMonthLabel(month),
          ),
        )
        .toList();
  }

  String _buildCategoryLabel(Category? category) {
    if (category == null) {
      return 'Uncategorized';
    }

    return category.name;
  }

  String _buildMonthLabel(DateTime month) {
    const monthLabels = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${monthLabels[month.month - 1]} ${month.year}';
  }
}
