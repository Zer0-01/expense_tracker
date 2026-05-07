import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import 'tables/categories.dart';
import 'tables/expenses.dart';

part 'app_database.g.dart';

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final databaseFile = File(
      path.join(documentsDirectory.path, 'expense_tracker.sqlite'),
    );

    return NativeDatabase.createInBackground(databaseFile);
  });
}

class ExpenseWithCategory {
  const ExpenseWithCategory({required this.expense, required this.category});

  final Expense expense;
  final Category? category;
}

@DriftDatabase(tables: [Categories, Expenses])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  static const defaultCategoryNames = <String>[
    'Food',
    'Transport',
    'Bills',
    'Shopping',
    'Health',
    'Entertainment',
    'Other',
  ];

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await _seedDefaultCategories();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.createTable(categories);
        await customStatement(
          'ALTER TABLE expenses ADD COLUMN category_id INTEGER REFERENCES categories (id)',
        );
      }

      if (from < 4) {
        await transaction(() async {
          await customStatement('ALTER TABLE expenses RENAME TO expenses_old');
          await m.createTable(expenses);

          if (from >= 3) {
            await customStatement('''
              INSERT INTO expenses (
                id,
                title,
                amount_in_cents,
                category_id,
                occurred_on,
                note
              )
              SELECT
                expenses_old.id,
                expenses_old.title,
                expenses_old.amount_in_cents,
                (
                  SELECT expense_categories.category_id
                  FROM expense_categories
                  WHERE expense_categories.expense_id = expenses_old.id
                  ORDER BY expense_categories.id ASC
                  LIMIT 1
                ),
                expenses_old.occurred_on,
                expenses_old.note
              FROM expenses_old
            ''');
          } else {
            await customStatement('''
              INSERT INTO expenses (
                id,
                title,
                amount_in_cents,
                category_id,
                occurred_on,
                note
              )
              SELECT
                id,
                title,
                amount_in_cents,
                category_id,
                occurred_on,
                note
              FROM expenses_old
            ''');
          }

          await customStatement('DROP TABLE expenses_old');

          if (from >= 3) {
            await customStatement('DROP TABLE expense_categories');
          }
        });
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await _seedDefaultCategories();
    },
  );

  Future<void> _seedDefaultCategories() async {
    await batch((batch) {
      batch.insertAll(
        categories,
        defaultCategoryNames.map(
          (name) => CategoriesCompanion.insert(name: name),
        ),
        mode: InsertMode.insertOrIgnore,
      );
    });
  }

  Future<List<Category>> getCategories() {
    return (select(categories)
      ..orderBy([(table) => OrderingTerm.asc(table.name)])).get();
  }

  Future<void> createExpense({
    required String title,
    required int amountInCents,
    required DateTime occurredOn,
    int? categoryId,
    String? note,
  }) async {
    await into(expenses).insert(
      ExpensesCompanion.insert(
        title: title,
        amountInCents: amountInCents,
        categoryId: Value(categoryId),
        occurredOn: Value(occurredOn),
        note: Value(note),
      ),
    );
  }

  Future<List<ExpenseWithCategory>> getExpensesWithCategory({
    String searchQuery = '',
    int? categoryId,
    DateTime? month,
    int page = 1,
    int limit = 20,
  }) async {
    final normalizedQuery = searchQuery.trim().toLowerCase();
    final query = select(expenses).join([
      leftOuterJoin(categories, categories.id.equalsExp(expenses.categoryId)),
    ]);

    if (normalizedQuery.isNotEmpty) {
      final searchPattern = '%$normalizedQuery%';
      query.where(
        expenses.title.lower().like(searchPattern) |
            expenses.note.lower().like(searchPattern),
      );
    }

    if (categoryId != null) {
      query.where(expenses.categoryId.equals(categoryId));
    }

    if (month != null) {
      final monthStart = DateTime(month.year, month.month);
      final nextMonth =
          month.month == DateTime.monthsPerYear
              ? DateTime(month.year + 1, 1)
              : DateTime(month.year, month.month + 1);
      query.where(
        expenses.occurredOn.isBiggerOrEqualValue(monthStart) &
            expenses.occurredOn.isSmallerThanValue(nextMonth),
      );
    }

    final rows =
        await (query
              ..orderBy([
                OrderingTerm(
                  expression: expenses.occurredOn,
                  mode: OrderingMode.desc,
                ),
                OrderingTerm(expression: expenses.id, mode: OrderingMode.desc),
              ])
              ..limit(limit, offset: (page - 1) * limit))
            .get();

    return rows.map((row) {
      return ExpenseWithCategory(
        expense: row.readTable(expenses),
        category: row.readTableOrNull(categories),
      );
    }).toList();
  }

  Future<int> getExpensesTotal({
    String searchQuery = '',
    int? categoryId,
    DateTime? month,
  }) async {
    final normalizedQuery = searchQuery.trim().toLowerCase();
    final countExpression = expenses.id.count();
    final query = selectOnly(expenses)..addColumns([countExpression]);

    if (normalizedQuery.isNotEmpty) {
      final searchPattern = '%$normalizedQuery%';
      query.where(
        expenses.title.lower().like(searchPattern) |
            expenses.note.lower().like(searchPattern),
      );
    }

    if (categoryId != null) {
      query.where(expenses.categoryId.equals(categoryId));
    }

    if (month != null) {
      final monthStart = DateTime(month.year, month.month);
      final nextMonth =
          month.month == DateTime.monthsPerYear
              ? DateTime(month.year + 1, 1)
              : DateTime(month.year, month.month + 1);
      query.where(
        expenses.occurredOn.isBiggerOrEqualValue(monthStart) &
            expenses.occurredOn.isSmallerThanValue(nextMonth),
      );
    }

    final row = await query.getSingle();

    return row.read(countExpression) ?? 0;
  }

  Future<List<DateTime>> getExpenseMonths() async {
    final rows =
        await (select(expenses)..orderBy([
          (table) => OrderingTerm(
            expression: table.occurredOn,
            mode: OrderingMode.desc,
          ),
        ])).get();
    final seenKeys = <String>{};
    final months = <DateTime>[];

    for (final expense in rows) {
      final monthStart = DateTime(
        expense.occurredOn.year,
        expense.occurredOn.month,
      );
      final key =
          '${monthStart.year}-${monthStart.month.toString().padLeft(2, '0')}';

      if (seenKeys.add(key)) {
        months.add(monthStart);
      }
    }

    return months;
  }
}
