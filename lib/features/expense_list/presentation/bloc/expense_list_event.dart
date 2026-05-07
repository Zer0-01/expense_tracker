sealed class ExpenseListEvent {
  const ExpenseListEvent();
}

class ExpenseListRequested extends ExpenseListEvent {
  const ExpenseListRequested();
}

class ExpenseListRetryRequested extends ExpenseListEvent {
  const ExpenseListRetryRequested();
}

class ExpenseListSearchChanged extends ExpenseListEvent {
  const ExpenseListSearchChanged(this.query);

  final String query;
}

class ExpenseListCategoryChanged extends ExpenseListEvent {
  const ExpenseListCategoryChanged(this.categoryId);

  final int? categoryId;
}

class ExpenseListMonthChanged extends ExpenseListEvent {
  const ExpenseListMonthChanged(this.month);

  final DateTime? month;
}

class ExpenseListNextPageRequested extends ExpenseListEvent {
  const ExpenseListNextPageRequested();
}
