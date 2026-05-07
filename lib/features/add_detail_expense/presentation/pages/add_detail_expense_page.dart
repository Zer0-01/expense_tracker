import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/utils/app_currency_formatter.dart';
import '../../domain/entities/expense_category_option.dart';
import '../../domain/usecases/create_expense_usecase.dart';
import '../../domain/usecases/get_expense_categories_usecase.dart';
import '../bloc/add_detail_expense_bloc.dart';
import '../bloc/add_detail_expense_event.dart';
import '../bloc/add_detail_expense_state.dart';

class _SelectOption {
  const _SelectOption({required this.value, required this.label});

  final int? value;
  final String label;
}

@RoutePage()
class AddDetailExpensePage extends StatelessWidget {
  const AddDetailExpensePage({super.key, required this.amount});

  final String amount;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (_) => AddDetailExpenseBloc(
            amountInCents: _parseAmountInCents(amount),
            getExpenseCategoriesUseCase: getIt<GetExpenseCategoriesUseCase>(),
            createExpenseUseCase: getIt<CreateExpenseUseCase>(),
          ),
      child: _AddDetailExpenseView(amount: amount),
    );
  }

  int _parseAmountInCents(String amount) {
    final normalized = amount.replaceAll('.', '');

    return int.tryParse(normalized) ?? 0;
  }
}

class _AddDetailExpenseView extends StatelessWidget {
  const _AddDetailExpenseView({required this.amount});

  final String amount;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AddDetailExpenseBloc, AddDetailExpenseState>(
      listenWhen:
          (previous, current) =>
              previous.status != current.status ||
              previous.submissionMessage != current.submissionMessage,
      listener: (context, state) {
        if (state.status == AddDetailExpenseStatus.success) {
          context.router.pop(true);
          return;
        }

        if (state.submissionMessage != null &&
            state.status == AddDetailExpenseStatus.failure) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.submissionMessage!)));
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Add Detail Expense')),
        body: BlocBuilder<AddDetailExpenseBloc, AddDetailExpenseState>(
          builder: (context, state) {
            return ListView(
              children: [
                _AmountWidget(amount: amount),
                _TitleFormWidget(showTitleError: state.showTitleError),
                _CategoryFormWidget(
                  value: state.selectedCategoryId,
                  categories: state.categories,
                ),

                _DateFormWidget(
                  isSaving: state.isSaving,
                  occuredOn: state.occurredOn,
                ),
                _NoteFormWidget(),
                _SaveButtonWidget(isSaving: state.isSaving),
              ],
            );
          },
        ),
      ),
    );
  }

}

class _AmountWidget extends StatelessWidget {
  const _AmountWidget({required this.amount});

  final String amount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Padding(
      padding: const EdgeInsets.only(
        left: 16.0,
        right: 16.0,
        top: 16.0,
        bottom: 8.0,
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.cardTheme.color,
          border: Border.all(color: theme.dividerColor),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          AppCurrencyFormatter.formatDecimalString(amount, locale: locale),
          key: const Key('detail_amount_display'),
          style: theme.textTheme.headlineMedium,
        ),
      ),
    );
  }
}

class _TitleFormWidget extends StatelessWidget {
  const _TitleFormWidget({required this.showTitleError});

  final bool showTitleError;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: TextField(
        key: const Key('detail_title_field'),
        onChanged: (value) {
          context.read<AddDetailExpenseBloc>().add(
            AddDetailExpenseTitleChanged(value),
          );
        },
        decoration: InputDecoration(
          labelText: 'Title',
          hintText: 'Enter expense title',
          errorText: showTitleError ? 'Title is required' : null,
        ),
      ),
    );
  }
}

class _DateFormWidget extends StatelessWidget {
  const _DateFormWidget({required this.isSaving, required this.occuredOn});

  final bool isSaving;
  final DateTime occuredOn;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: OutlinedButton(
        key: const Key('detail_date_button'),
        onPressed: isSaving ? null : () => _pickDate(context, occuredOn),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Date'),
            Text(_formatDate(occuredOn), key: const Key('detail_date_value')),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate(BuildContext context, DateTime currentDate) async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: currentDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (selectedDate == null || !context.mounted) {
      return;
    }

    context.read<AddDetailExpenseBloc>().add(
      AddDetailExpenseOccurredOnChanged(selectedDate),
    );
  }

  String _formatDate(DateTime value) {
    final normalized = DateTime(value.year, value.month, value.day);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    if (normalized == today) {
      return 'Today';
    }

    if (normalized == yesterday) {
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

    return '${monthLabels[normalized.month - 1]} ${normalized.day}, ${normalized.year}';
  }
}

class _NoteFormWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: TextField(
        key: const Key('detail_note_field'),
        minLines: 3,
        maxLines: 5,
        onChanged: (value) {
          context.read<AddDetailExpenseBloc>().add(
            AddDetailExpenseNoteChanged(value),
          );
        },
        decoration: const InputDecoration(
          labelText: 'Note',
          hintText: 'Add an optional note',
          alignLabelWithHint: true,
        ),
      ),
    );
  }
}

class _SaveButtonWidget extends StatelessWidget {
  const _SaveButtonWidget({required this.isSaving});

  final bool isSaving;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 8.0,
        left: 16.0,
        right: 16.0,
        bottom: 16.0,
      ),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          key: const Key('save_expense_button'),
          onPressed:
              isSaving
                  ? null
                  : () {
                    context.read<AddDetailExpenseBloc>().add(
                      const AddDetailExpenseSavePressed(),
                    );
                  },
          child:
              isSaving
                  ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                  : const Text('Save Expense'),
        ),
      ),
    );
  }
}

class _CategoryFormWidget extends StatefulWidget {
  const _CategoryFormWidget({required this.value, required this.categories});

  final List<ExpenseCategoryOption> categories;
  final int? value;

  @override
  State<_CategoryFormWidget> createState() => _CategoryFormWidgetState();
}

class _CategoryFormWidgetState extends State<_CategoryFormWidget> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _selectedLabel);
  }

  @override
  void didUpdateWidget(covariant _CategoryFormWidget oldWidget) {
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
    final options = _buildCategoryOptions(widget.categories);

    return options
            .where((option) => option.value == widget.value)
            .map((option) => option.label)
            .firstOrNull ??
        '';
  }

  @override
  Widget build(BuildContext context) {
    final options = _buildCategoryOptions(widget.categories);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: TextFormField(
        controller: _controller,
        readOnly: true,
        onTap: () async {
          final selection = await showModalBottomSheet<_SelectOption>(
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
            context.read<AddDetailExpenseBloc>().add(
              AddDetailExpenseCategoryChanged(selection.value),
            );
          }
        },
        decoration: InputDecoration(
          labelText: "Category",
          suffixIcon: const Icon(Icons.expand_more),
        ),
      ),
    );
  }

  List<_SelectOption> _buildCategoryOptions(
    List<ExpenseCategoryOption> categories,
  ) {
    return [
      const _SelectOption(value: null, label: 'Uncategorized'),
      ...categories.map(
        (category) => _SelectOption(value: category.id, label: category.name),
      ),
    ];
  }
}
