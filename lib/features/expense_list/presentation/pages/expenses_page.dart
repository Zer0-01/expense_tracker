import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/app_currency_formatter.dart';
import '../../domain/entities/expense_category_filter_option.dart';
import '../../domain/entities/expense_list_item.dart';
import '../../domain/entities/expense_month_filter_option.dart';
import '../../domain/usecases/get_expense_list_categories_usecase.dart';
import '../../domain/usecases/get_expense_list_months_usecase.dart';
import '../../domain/usecases/get_expenses_usecase.dart';
import '../bloc/expense_list_bloc.dart';
import '../bloc/expense_list_event.dart';
import '../bloc/expense_list_state.dart';

@RoutePage()
class ExpensesPage extends StatelessWidget {
  const ExpensesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (_) => ExpenseListBloc(
            getIt<GetExpensesUseCase>(),
            getIt<GetExpenseListCategoriesUseCase>(),
            getIt<GetExpenseListMonthsUseCase>(),
          )..add(const ExpenseListRequested()),
      child: const _ExpensesView(),
    );
  }
}

class _ExpensesView extends StatefulWidget {
  const _ExpensesView();

  @override
  State<_ExpensesView> createState() => _ExpensesViewState();
}

class _ExpensesViewState extends State<_ExpensesView> {
  late final TextEditingController _searchController;
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<ExpenseListBloc>().add(const ExpenseListNextPageRequested());
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) {
      return false;
    }

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;

    return currentScroll >= (maxScroll * 0.9);
  }

  void _onSearchChanged(String value) {
    context.read<ExpenseListBloc>().add(ExpenseListSearchChanged(value));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Expenses')),
      body: BlocBuilder<ExpenseListBloc, ExpenseListState>(
        builder: (context, state) {
          return ListView(
            controller: _scrollController,
            padding: const EdgeInsets.all(20),
            children: [
              _OverviewCard(
                status: state.status,
                totalSpent: state.totalSpent,
                expenseCount: state.expenses.length,
                total: state.total,
                page: state.page,
                limit: state.limit,
              ),
              const SizedBox(height: 20),
              if (state.status == ExpenseListStatus.success)
                _ExpenseFilters(
                  searchController: _searchController,
                  availableCategories: state.availableCategories,
                  availableMonths: state.availableMonths,
                  selectedCategoryId: state.selectedCategoryId,
                  selectedMonth: state.selectedMonth,
                  onSearchChanged: _onSearchChanged,
                ),
              const SizedBox(height: 20),
              _ExpenseList(
                expenses: state.expenses,
                sections: state.sections,
                status: state.status,
                hasReachedMax: state.hasReachedMax,
                paginationStatus: state.paginationStatus,
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final saved = await context.pushRoute<bool>(const AddExpenseRoute());

          if (saved == true && context.mounted) {
            context.read<ExpenseListBloc>().add(const ExpenseListRequested());
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Expense saved successfully')),
            );
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _ExpenseFilters extends StatelessWidget {
  const _ExpenseFilters({
    required this.searchController,
    required this.availableCategories,
    required this.availableMonths,
    required this.selectedCategoryId,
    required this.selectedMonth,
    required this.onSearchChanged,
  });

  final TextEditingController searchController;
  final List<ExpenseCategoryFilterOption> availableCategories;
  final List<ExpenseMonthFilterOption> availableMonths;
  final int? selectedCategoryId;
  final DateTime? selectedMonth;
  final ValueChanged<String> onSearchChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          key: const Key('expenses_search_field'),
          controller: searchController,
          onChanged: onSearchChanged,
          decoration: const InputDecoration(
            hintText: 'Search by title or note',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _CategorySelectField(
                key: const Key('expenses_category_filter'),
                value: selectedCategoryId,
                onSelected: (value) {
                  context.read<ExpenseListBloc>().add(
                    ExpenseListCategoryChanged(value),
                  );
                },
                availableCategories: availableCategories,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MonthSelectField(
                key: const Key('expenses_month_filter'),
                value: selectedMonth,
                onSelected: (value) {
                  context.read<ExpenseListBloc>().add(
                    ExpenseListMonthChanged(value),
                  );
                },
                availableMonths: availableMonths,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ExpenseList extends StatelessWidget {
  const _ExpenseList({
    required this.expenses,
    required this.sections,
    required this.status,
    required this.hasReachedMax,
    required this.paginationStatus,
  });

  final List<ExpenseListItem> expenses;
  final List<ExpenseListSection> sections;
  final ExpenseListStatus status;
  final bool hasReachedMax;
  final GetPaginationListStatus paginationStatus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (status == ExpenseListStatus.initial ||
        status == ExpenseListStatus.loading) {
      return ListView.separated(
        shrinkWrap: true,
        itemBuilder:
            (context, index) => Skeletonizer(
              child: Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),

                  title: Text(BoneMock.title),
                  subtitle: Text(BoneMock.subtitle),
                ),
              ),
            ),
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemCount: 3,
      );
    }

    if (status == ExpenseListStatus.failure) {
      return SizedBox.shrink();
    }

    if (status == ExpenseListStatus.empty) {
      return SizedBox.shrink();
    }

    if (status == ExpenseListStatus.success) {
      final shouldShowPaginationLoader =
          !hasReachedMax &&
          paginationStatus == GetPaginationListStatus.loading;
      final itemCount = sections.length + (shouldShowPaginationLoader ? 1 : 0);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Recent Expenses', style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          if (sections.isEmpty)
            const _NoMatchingExpensesState()
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: itemCount,
              itemBuilder: (context, index) {
                if (index >= sections.length) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: CircularProgressIndicator(
                        key: Key('expenses_load_more_indicator'),
                      ),
                    ),
                  );
                }

                return _ExpenseSection(section: sections[index]);
              },
            ),
        ],
      );
    }

    return const SizedBox.shrink();
  }
}

class _CategorySelectField extends StatefulWidget {
  const _CategorySelectField({
    super.key,
    required this.value,
    required this.onSelected,
    required this.availableCategories,
  });

  final int? value;
  final ValueChanged<int?> onSelected;
  final List<ExpenseCategoryFilterOption> availableCategories;

  @override
  State<_CategorySelectField> createState() => _CategorySelectFieldState();
}

class _CategorySelectFieldState extends State<_CategorySelectField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _selectedLabel);
  }

  @override
  void didUpdateWidget(covariant _CategorySelectField oldWidget) {
    super.didUpdateWidget(oldWidget);

    final nextLabel = _selectedLabel;
    if (_controller.text != nextLabel) {
      _controller.text = nextLabel;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _selectedLabel {
    return _buildOptions()
            .where((option) => option.value == widget.value)
            .map((option) => option.label)
            .firstOrNull ??
        '';
  }

  @override
  Widget build(BuildContext context) {
    final options = _buildOptions();

    return TextFormField(
      controller: _controller,
      readOnly: true,
      onTap: () async {
        final selection = await showModalBottomSheet<_CategorySelectOption>(
          context: context,
          showDragHandle: true,
          builder: (context) {
            return SafeArea(
              child: ListView(
                shrinkWrap: true,
                children:
                    options.map((option) {
                      final isSelected = option.value == widget.value;

                      return ListTile(
                        title: Text(option.label),
                        trailing: isSelected ? const Icon(Icons.check) : null,
                        onTap: () {
                          Navigator.of(context).pop(option);
                        },
                      );
                    }).toList(),
              ),
            );
          },
        );

        if (selection != null && context.mounted) {
          widget.onSelected(selection.value);
        }
      },
      decoration: const InputDecoration(
        labelText: 'Category',
        suffixIcon: Icon(Icons.expand_more),
      ),
    );
  }

  List<_CategorySelectOption> _buildOptions() {
    return [
      const _CategorySelectOption(value: null, label: 'All Categories'),
      ...widget.availableCategories.map(
        (category) =>
            _CategorySelectOption(value: category.id, label: category.name),
      ),
    ];
  }
}

class _CategorySelectOption {
  const _CategorySelectOption({required this.value, required this.label});

  final int? value;
  final String label;
}

class _MonthSelectField extends StatefulWidget {
  const _MonthSelectField({
    super.key,
    required this.value,
    required this.onSelected,
    required this.availableMonths,
  });

  final DateTime? value;
  final ValueChanged<DateTime?> onSelected;
  final List<ExpenseMonthFilterOption> availableMonths;

  @override
  State<_MonthSelectField> createState() => _MonthSelectFieldState();
}

class _MonthSelectFieldState extends State<_MonthSelectField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _selectedLabel);
  }

  @override
  void didUpdateWidget(covariant _MonthSelectField oldWidget) {
    super.didUpdateWidget(oldWidget);

    final nextLabel = _selectedLabel;
    if (_controller.text != nextLabel) {
      _controller.text = nextLabel;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _selectedLabel {
    return _buildOptions()
            .where((option) => option.value == widget.value)
            .map((option) => option.label)
            .firstOrNull ??
        '';
  }

  @override
  Widget build(BuildContext context) {
    final options = _buildOptions();

    return TextFormField(
      controller: _controller,
      readOnly: true,
      onTap: () async {
        final selection = await showModalBottomSheet<_MonthSelectOption>(
          context: context,
          showDragHandle: true,
          builder: (context) {
            return SafeArea(
              child: ListView(
                shrinkWrap: true,
                children:
                    options.map((option) {
                      final isSelected = option.value == widget.value;

                      return ListTile(
                        title: Text(option.label),
                        trailing: isSelected ? const Icon(Icons.check) : null,
                        onTap: () {
                          Navigator.of(context).pop(option);
                        },
                      );
                    }).toList(),
              ),
            );
          },
        );

        if (selection != null && context.mounted) {
          widget.onSelected(selection.value);
        }
      },
      decoration: const InputDecoration(
        labelText: 'Month',
        suffixIcon: Icon(Icons.expand_more),
      ),
    );
  }

  List<_MonthSelectOption> _buildOptions() {
    return [
      const _MonthSelectOption(value: null, label: 'All Months'),
      ...widget.availableMonths.map(
        (month) =>
            _MonthSelectOption(value: month.monthStart, label: month.label),
      ),
    ];
  }
}

class _MonthSelectOption {
  const _MonthSelectOption({required this.value, required this.label});

  final DateTime? value;
  final String label;
}

class _ExpenseSection extends StatelessWidget {
  const _ExpenseSection({required this.section});

  final ExpenseListSection section;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            section.title,
            key: Key('expense_section_${section.title}'),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          ...section.expenses.map((expense) => _ExpenseCard(expense: expense)),
        ],
      ),
    );
  }
}

class _NoMatchingExpensesState extends StatelessWidget {
  const _NoMatchingExpensesState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Icon(
            Icons.search_off_outlined,
            size: 40,
            color: theme.colorScheme.onSurface,
          ),
          const SizedBox(height: 12),
          Text(
            'No matching expenses',
            key: const Key('expenses_filtered_empty_title'),
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Try a different search term or adjust the category or month filter.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.totalSpent,
    required this.expenseCount,
    required this.total,
    required this.page,
    required this.limit,
    required this.status,
  });

  final double totalSpent;
  final int expenseCount;
  final int total;
  final int page;
  final int limit;
  final ExpenseListStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (status == ExpenseListStatus.loading ||
                status == ExpenseListStatus.loading) ...[
              Skeletonizer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(BoneMock.title),
                    Text(BoneMock.subtitle),
                    Text(BoneMock.address),
                  ],
                ),
              ),
            ] else if (status == ExpenseListStatus.failure) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      border: Border.all(color: theme.colorScheme.error),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.error_outline,
                      color: theme.colorScheme.error,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Unable to refresh totals',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Your latest expense summary could not be loaded.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: theme.colorScheme.error),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'Check your recent changes or try again in a moment.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
            ] else if (status == ExpenseListStatus.empty) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      border: Border.all(color: theme.dividerColor),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.receipt_long_outlined,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'No expenses yet',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Add your first expense to start building a summary.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: theme.dividerColor),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'Totals will appear here once at least one transaction is saved.',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ] else if (status == ExpenseListStatus.success) ...[
              Text('Total Spent', style: theme.textTheme.bodyMedium),
              const SizedBox(height: 8),
              Text(
                AppCurrencyFormatter.formatAmount(totalSpent, locale: locale),
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: theme.dividerColor),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$expenseCount transactions',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ] else ...[
              const SizedBox.shrink(),
            ],
          ],
        ),
      ),
    );
  }
}

class _ExpenseCard extends StatelessWidget {
  const _ExpenseCard({required this.expense});

  final ExpenseListItem expense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            border: Border.all(color: theme.dividerColor),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.receipt_long_outlined),
        ),
        title: Text(expense.title),
        subtitle: _ExpenseSubtitle(expense: expense),
        trailing: Text(
          AppCurrencyFormatter.formatAmount(expense.amount, locale: locale),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _ExpenseSubtitle extends StatelessWidget {
  const _ExpenseSubtitle({required this.expense});

  final ExpenseListItem expense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final note = expense.note?.trim();

    if (note == null || note.isEmpty) {
      return Text(expense.category);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(expense.category),
        const SizedBox(height: 2),
        Text(
          note,
          style: theme.textTheme.bodySmall,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
