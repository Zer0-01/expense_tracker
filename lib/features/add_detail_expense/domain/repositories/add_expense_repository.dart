import '../entities/create_expense_input.dart';
import '../entities/expense_category_option.dart';

abstract class AddExpenseRepository {
  Future<List<ExpenseCategoryOption>> getCategories();

  Future<void> createExpense(CreateExpenseInput input);
}
