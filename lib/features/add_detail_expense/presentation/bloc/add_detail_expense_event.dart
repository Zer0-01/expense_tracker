sealed class AddDetailExpenseEvent {
  const AddDetailExpenseEvent();
}

final class AddDetailExpenseInitialized extends AddDetailExpenseEvent {
  const AddDetailExpenseInitialized();
}

final class AddDetailExpenseTitleChanged extends AddDetailExpenseEvent {
  const AddDetailExpenseTitleChanged(this.title);

  final String title;
}

final class AddDetailExpenseCategoryChanged extends AddDetailExpenseEvent {
  const AddDetailExpenseCategoryChanged(this.categoryId);

  final int? categoryId;
}

final class AddDetailExpenseOccurredOnChanged extends AddDetailExpenseEvent {
  const AddDetailExpenseOccurredOnChanged(this.occurredOn);

  final DateTime occurredOn;
}

final class AddDetailExpenseNoteChanged extends AddDetailExpenseEvent {
  const AddDetailExpenseNoteChanged(this.note);

  final String note;
}

final class AddDetailExpenseSavePressed extends AddDetailExpenseEvent {
  const AddDetailExpenseSavePressed();
}
