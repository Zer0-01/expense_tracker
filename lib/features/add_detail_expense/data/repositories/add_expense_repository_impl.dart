import '../../domain/entities/create_expense_input.dart';
import '../../domain/entities/expense_category_option.dart';
import '../../domain/repositories/add_expense_repository.dart';
import '../datasources/add_expense_local_datasource.dart';

class AddExpenseRepositoryImpl implements AddExpenseRepository {
  const AddExpenseRepositoryImpl(this._localDataSource);

  final AddExpenseLocalDataSource _localDataSource;

  @override
  Future<void> createExpense(CreateExpenseInput input) {
    return _localDataSource.createExpense(
      title: input.title,
      amountInCents: input.amountInCents,
      categoryId: input.categoryId,
      occurredOn: input.occurredOn,
      note: input.note,
    );
  }

  @override
  Future<List<ExpenseCategoryOption>> getCategories() async {
    final categories = await _localDataSource.getCategories();

    return categories
        .map(
          (category) =>
              ExpenseCategoryOption(id: category.id, name: category.name),
        )
        .toList();
  }
}
