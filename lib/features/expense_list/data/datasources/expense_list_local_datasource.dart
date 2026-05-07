import '../../../../core/database/app_database.dart';

class ExpenseListLocalDataSource {
  const ExpenseListLocalDataSource(this._database);

  final AppDatabase _database;

  Future<List<ExpenseWithCategory>> getExpenses({
    String searchQuery = '',
    int? categoryId,
    DateTime? month,
    int page = 1,
    int limit = 20,
  }) {
    return _database.getExpensesWithCategory(
      searchQuery: searchQuery,
      categoryId: categoryId,
      month: month,
      page: page,
      limit: limit,
    );
  }

  Future<int> getExpensesTotal({
    String searchQuery = '',
    int? categoryId,
    DateTime? month,
  }) {
    return _database.getExpensesTotal(
      searchQuery: searchQuery,
      categoryId: categoryId,
      month: month,
    );
  }

  Future<List<Category>> getCategories() {
    return _database.getCategories();
  }

  Future<List<DateTime>> getExpenseMonths() {
    return _database.getExpenseMonths();
  }
}
