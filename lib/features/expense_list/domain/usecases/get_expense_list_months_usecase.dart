import '../entities/expense_month_filter_option.dart';
import '../repositories/expense_list_repository.dart';

class GetExpenseListMonthsUseCase {
  const GetExpenseListMonthsUseCase(this._repository);

  final ExpenseListRepository _repository;

  Future<List<ExpenseMonthFilterOption>> call() {
    return _repository.getExpenseMonths();
  }
}
