class ExpenseListItem {
  const ExpenseListItem({
    required this.title,
    required this.category,
    required this.amount,
    required this.occurredOn,
    this.note,
  });

  final String title;
  final String category;
  final double amount;
  final DateTime occurredOn;
  final String? note;
}
