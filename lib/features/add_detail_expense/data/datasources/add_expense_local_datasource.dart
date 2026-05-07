import '../../../../core/database/app_database.dart';

class AddExpenseLocalDataSource {
  const AddExpenseLocalDataSource(this._database);

  final AppDatabase _database;

  Future<List<Category>> getCategories() {
    return _database.getCategories();
  }

  Future<void> createExpense({
    required String title,
    required int amountInCents,
    required DateTime occurredOn,
    int? categoryId,
    String? note,
  }) {
    return _database.createExpense(
      title: title,
      amountInCents: amountInCents,
      categoryId: categoryId,
      occurredOn: occurredOn,
      note: note,
    );
  }
}
