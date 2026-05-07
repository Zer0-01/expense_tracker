sealed class AddExpenseEvent {
  const AddExpenseEvent();
}

final class AddExpenseKeyPressed extends AddExpenseEvent {
  const AddExpenseKeyPressed(this.value);

  final String value;
}
