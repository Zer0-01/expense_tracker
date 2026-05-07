import '../../domain/entities/expense_category_filter_option.dart';
import '../../domain/entities/expense_list_item.dart';
import '../../domain/entities/expense_month_filter_option.dart';

enum ExpenseListStatus { initial, loading, success, empty, failure }
enum GetPaginationListStatus { initial, loading, success, failure }

class ExpenseListSection {
  const ExpenseListSection({required this.title, required this.expenses});

  final String title;
  final List<ExpenseListItem> expenses;
}

class ExpenseListState {
  const ExpenseListState({
    this.status = ExpenseListStatus.initial,
    this.expenses = const <ExpenseListItem>[],
    this.availableCategories = const <ExpenseCategoryFilterOption>[],
    this.availableMonths = const <ExpenseMonthFilterOption>[],
    this.hasInitializedMonthFilter = false,
    this.searchQuery = '',
    this.selectedCategoryId,
    this.selectedMonth,
    this.page = 1,
    this.limit = 10,
    this.total = 0,
    this.hasReachedMax = false,
    this.paginationStatus = GetPaginationListStatus.initial,
    this.errorMessage,
  });

  final ExpenseListStatus status;
  final List<ExpenseListItem> expenses;
  final List<ExpenseCategoryFilterOption> availableCategories;
  final List<ExpenseMonthFilterOption> availableMonths;
  final bool hasInitializedMonthFilter;
  final String searchQuery;
  final int? selectedCategoryId;
  final DateTime? selectedMonth;
  final int page;
  final int limit;
  final int total;
  final bool hasReachedMax;
  final GetPaginationListStatus paginationStatus;
  final String? errorMessage;

  bool get hasActiveFilters =>
      searchQuery.trim().isNotEmpty ||
      selectedCategoryId != null ||
      selectedMonth != null;

  double get totalSpent =>
      expenses.fold<double>(0, (sum, expense) => sum + expense.amount);

  List<ExpenseListSection> get sections {
    final grouped = <DateTime, List<ExpenseListItem>>{};

    for (final expense in expenses) {
      final localDate = expense.occurredOn.toLocal();
      final dayKey = DateTime(localDate.year, localDate.month, localDate.day);
      grouped.putIfAbsent(dayKey, () => <ExpenseListItem>[]).add(expense);
    }

    return grouped.entries.map((entry) {
      return ExpenseListSection(
        title: _buildSectionLabel(entry.key),
        expenses: entry.value,
      );
    }).toList();
  }

  ExpenseListState copyWith({
    ExpenseListStatus? status,
    List<ExpenseListItem>? expenses,
    List<ExpenseCategoryFilterOption>? availableCategories,
    List<ExpenseMonthFilterOption>? availableMonths,
    bool? hasInitializedMonthFilter,
    String? searchQuery,
    int? selectedCategoryId,
    bool clearSelectedCategoryId = false,
    DateTime? selectedMonth,
    bool clearSelectedMonth = false,
    int? page,
    int? limit,
    int? total,
    bool? hasReachedMax,
    GetPaginationListStatus? paginationStatus,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return ExpenseListState(
      status: status ?? this.status,
      expenses: expenses ?? this.expenses,
      availableCategories: availableCategories ?? this.availableCategories,
      availableMonths: availableMonths ?? this.availableMonths,
      hasInitializedMonthFilter:
          hasInitializedMonthFilter ?? this.hasInitializedMonthFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategoryId:
          clearSelectedCategoryId
              ? null
              : selectedCategoryId ?? this.selectedCategoryId,
      selectedMonth:
          clearSelectedMonth ? null : selectedMonth ?? this.selectedMonth,
      page: page ?? this.page,
      limit: limit ?? this.limit,
      total: total ?? this.total,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      paginationStatus: paginationStatus ?? this.paginationStatus,
      errorMessage:
          clearErrorMessage ? null : errorMessage ?? this.errorMessage,
    );
  }

  String _buildSectionLabel(DateTime day) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    if (_isSameDay(day, today)) {
      return 'Today';
    }

    if (_isSameDay(day, yesterday)) {
      return 'Yesterday';
    }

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

    return '${monthLabels[day.month - 1]} ${day.day}, ${day.year}';
  }

  bool _isSameDay(DateTime left, DateTime right) {
    return left.year == right.year &&
        left.month == right.month &&
        left.day == right.day;
  }
}
