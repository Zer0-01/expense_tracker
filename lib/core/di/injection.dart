import 'package:get_it/get_it.dart';

import '../database/app_database.dart';
import '../../features/add_detail_expense/data/datasources/add_expense_local_datasource.dart';
import '../../features/add_detail_expense/data/repositories/add_expense_repository_impl.dart';
import '../../features/add_detail_expense/domain/repositories/add_expense_repository.dart';
import '../../features/add_detail_expense/domain/usecases/create_expense_usecase.dart';
import '../../features/add_detail_expense/domain/usecases/get_expense_categories_usecase.dart';
import '../../features/expense_list/data/datasources/expense_list_local_datasource.dart';
import '../../features/expense_list/data/repositories/expense_list_repository_impl.dart';
import '../../features/expense_list/domain/repositories/expense_list_repository.dart';
import '../../features/expense_list/domain/usecases/get_expense_list_categories_usecase.dart';
import '../../features/expense_list/domain/usecases/get_expense_list_months_usecase.dart';
import '../../features/expense_list/domain/usecases/get_expenses_usecase.dart';

final GetIt getIt = GetIt.instance;

Future<void> configureDependencies({AppDatabase? database}) async {
  if (!getIt.isRegistered<AppDatabase>()) {
    getIt.registerSingleton<AppDatabase>(database ?? AppDatabase());
  }

  if (!getIt.isRegistered<ExpenseListLocalDataSource>()) {
    getIt.registerLazySingleton<ExpenseListLocalDataSource>(
      () => ExpenseListLocalDataSource(getIt<AppDatabase>()),
    );
  }

  if (!getIt.isRegistered<AddExpenseLocalDataSource>()) {
    getIt.registerLazySingleton<AddExpenseLocalDataSource>(
      () => AddExpenseLocalDataSource(getIt<AppDatabase>()),
    );
  }

  if (!getIt.isRegistered<ExpenseListRepository>()) {
    getIt.registerLazySingleton<ExpenseListRepository>(
      () => ExpenseListRepositoryImpl(getIt<ExpenseListLocalDataSource>()),
    );
  }

  if (!getIt.isRegistered<AddExpenseRepository>()) {
    getIt.registerLazySingleton<AddExpenseRepository>(
      () => AddExpenseRepositoryImpl(getIt<AddExpenseLocalDataSource>()),
    );
  }

  if (!getIt.isRegistered<GetExpensesUseCase>()) {
    getIt.registerLazySingleton<GetExpensesUseCase>(
      () => GetExpensesUseCase(getIt<ExpenseListRepository>()),
    );
  }

  if (!getIt.isRegistered<GetExpenseListCategoriesUseCase>()) {
    getIt.registerLazySingleton<GetExpenseListCategoriesUseCase>(
      () => GetExpenseListCategoriesUseCase(getIt<ExpenseListRepository>()),
    );
  }

  if (!getIt.isRegistered<GetExpenseListMonthsUseCase>()) {
    getIt.registerLazySingleton<GetExpenseListMonthsUseCase>(
      () => GetExpenseListMonthsUseCase(getIt<ExpenseListRepository>()),
    );
  }

  if (!getIt.isRegistered<GetExpenseCategoriesUseCase>()) {
    getIt.registerLazySingleton<GetExpenseCategoriesUseCase>(
      () => GetExpenseCategoriesUseCase(getIt<AddExpenseRepository>()),
    );
  }

  if (!getIt.isRegistered<CreateExpenseUseCase>()) {
    getIt.registerLazySingleton<CreateExpenseUseCase>(
      () => CreateExpenseUseCase(getIt<AddExpenseRepository>()),
    );
  }
}
