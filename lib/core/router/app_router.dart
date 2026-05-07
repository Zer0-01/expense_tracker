import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../features/add_detail_expense/presentation/pages/add_detail_expense_page.dart';
import '../../features/add_expense/presentation/pages/add_expense_page.dart';
import '../../features/expense_list/presentation/pages/expenses_page.dart';

part 'app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Page,Route')
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
        AutoRoute(page: ExpensesRoute.page, initial: true),
        AutoRoute(page: AddExpenseRoute.page),
        AutoRoute(page: AddDetailExpenseRoute.page),
      ];
}
