import 'expense_list_item.dart';

class PaginatedExpenseList {
  const PaginatedExpenseList({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
  });

  final List<ExpenseListItem> items;
  final int total;
  final int page;
  final int limit;

  bool get hasMore => page * limit < total;
}
