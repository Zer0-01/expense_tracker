import 'package:drift/drift.dart';

import 'categories.dart';

class Expenses extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get title => text().withLength(min: 1, max: 255)();

  IntColumn get amountInCents => integer()();

  IntColumn get categoryId =>
      integer().nullable().references(Categories, #id)();

  DateTimeColumn get occurredOn =>
      dateTime().clientDefault(() => DateTime.now())();

  TextColumn get note => text().nullable()();
}
