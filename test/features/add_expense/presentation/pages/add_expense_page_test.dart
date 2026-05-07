import 'package:expense_tracker/core/theme/app_theme.dart';
import 'package:expense_tracker/features/add_expense/presentation/pages/add_expense_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'renders the amount keypad and applies digit and backspace input',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const AddExpensePage(),
        ),
      );

      expect(find.text('Add Expense'), findsOneWidget);
      expect(find.byKey(const Key('amount_display')), findsOneWidget);
      expect(find.byKey(const Key('amount_keyboard')), findsOneWidget);
      expect(find.text('\$0.00'), findsOneWidget);

      await tester.tap(find.byKey(const Key('keypad_1')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('keypad_2')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('keypad_3')));
      await tester.pump();

      expect(find.text('\$1.23'), findsOneWidget);

      await tester.tap(find.byKey(const Key('keypad_backspace')));
      await tester.pump();
      expect(find.text('\$0.12'), findsOneWidget);

      await tester.tap(find.byKey(const Key('keypad_backspace')));
      await tester.pump();
      expect(find.text('\$0.01'), findsOneWidget);

      await tester.tap(find.byKey(const Key('keypad_backspace')));
      await tester.pump();
      expect(find.text('\$0.00'), findsOneWidget);

      await tester.tap(find.byKey(const Key('keypad_backspace')));
      await tester.pump();
      expect(find.text('\$0.00'), findsOneWidget);
    },
  );
}
