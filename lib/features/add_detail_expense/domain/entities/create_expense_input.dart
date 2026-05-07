class CreateExpenseInput {
  const CreateExpenseInput({
    required this.title,
    required this.amountInCents,
    required this.occurredOn,
    this.categoryId,
    this.note,
  });

  final String title;
  final int amountInCents;
  final int? categoryId;
  final DateTime occurredOn;
  final String? note;
}
