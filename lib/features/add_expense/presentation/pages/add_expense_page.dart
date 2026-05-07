import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/utils/app_currency_formatter.dart';
import '../bloc/add_expense_bloc.dart';
import '../bloc/add_expense_event.dart';
import '../bloc/add_expense_state.dart';

@RoutePage()
class AddExpensePage extends StatelessWidget {
  const AddExpensePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AddExpenseBloc(),
      child: _AddExpenseView(),
    );
  }
}

class _AddExpenseView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AddExpenseBloc, AddExpenseState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(title: const Text('Add Expense')),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _AmountDisplay(amount: state.amount)),
              Expanded(child: _AmountKeyboard()),
            ],
          ),
        );
      },
    );
  }
}

class _AmountDisplay extends StatelessWidget {
  const _AmountDisplay({required this.amount});

  final String amount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Center(
        child: Text(
          AppCurrencyFormatter.formatDecimalString(amount, locale: locale),
          key: const Key('amount_display'),
          style: theme.textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _AmountKeyboard extends StatelessWidget {
  static const _keys = <String>[
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    'backspace',
    '0',
    'next',
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        key: const Key('amount_keyboard'),
        itemCount: _keys.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.5,
        ),
        itemBuilder: (context, index) {
          final keyLabel = _keys[index];

          return _KeyboardKey(label: keyLabel);
        },
      ),
    );
  }
}

class _KeyboardKey extends StatelessWidget {
  const _KeyboardKey({ required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isBackspace = label == 'backspace';
    final isNext = label == 'next';

    return Material(
      color: theme.cardTheme.color,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: () async {
          if (label == 'next') {
            final saved = await context.pushRoute<bool>(
              AddDetailExpenseRoute(
                amount: context.read<AddExpenseBloc>().state.amount,
              ),
            );

            if (saved == true && context.mounted) {
              context.router.pop(true);
            }
            return;
          }

          context.read<AddExpenseBloc>().add(AddExpenseKeyPressed(label));
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          key: Key('keypad_$label'),
          decoration: BoxDecoration(
            border: Border.all(color: theme.dividerColor),
            borderRadius: BorderRadius.circular(20),
          ),
          alignment: Alignment.center,
          child:
              isBackspace
                  ? const Icon(Icons.backspace_outlined)
                  : isNext
                  ? const Icon(Icons.keyboard_arrow_right)
                  : Text(
                    label,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
        ),
      ),
    );
  }
}
