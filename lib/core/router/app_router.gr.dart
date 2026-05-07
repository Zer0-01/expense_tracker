// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'app_router.dart';

/// generated route for
/// [AddDetailExpensePage]
class AddDetailExpenseRoute extends PageRouteInfo<AddDetailExpenseRouteArgs> {
  AddDetailExpenseRoute({
    Key? key,
    required String amount,
    List<PageRouteInfo>? children,
  }) : super(
         AddDetailExpenseRoute.name,
         args: AddDetailExpenseRouteArgs(key: key, amount: amount),
         initialChildren: children,
       );

  static const String name = 'AddDetailExpenseRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<AddDetailExpenseRouteArgs>();
      return AddDetailExpensePage(key: args.key, amount: args.amount);
    },
  );
}

class AddDetailExpenseRouteArgs {
  const AddDetailExpenseRouteArgs({this.key, required this.amount});

  final Key? key;

  final String amount;

  @override
  String toString() {
    return 'AddDetailExpenseRouteArgs{key: $key, amount: $amount}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AddDetailExpenseRouteArgs) return false;
    return key == other.key && amount == other.amount;
  }

  @override
  int get hashCode => key.hashCode ^ amount.hashCode;
}

/// generated route for
/// [AddExpensePage]
class AddExpenseRoute extends PageRouteInfo<void> {
  const AddExpenseRoute({List<PageRouteInfo>? children})
    : super(AddExpenseRoute.name, initialChildren: children);

  static const String name = 'AddExpenseRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const AddExpensePage();
    },
  );
}

/// generated route for
/// [ExpensesPage]
class ExpensesRoute extends PageRouteInfo<void> {
  const ExpensesRoute({List<PageRouteInfo>? children})
    : super(ExpensesRoute.name, initialChildren: children);

  static const String name = 'ExpensesRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ExpensesPage();
    },
  );
}
