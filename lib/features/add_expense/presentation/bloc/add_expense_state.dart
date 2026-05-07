final class AddExpenseState {
  const AddExpenseState({this.amountDigits = ''});

  final String amountDigits;

  String get amount {
    if (amountDigits.isEmpty) {
      return '0.00';
    }

    final parsedValue = BigInt.tryParse(amountDigits);
    if (parsedValue == null) {
      return '0.00';
    }

    final major = parsedValue ~/ BigInt.from(100);
    final minor = (parsedValue % BigInt.from(100)).toInt();

    return '$major.${minor.toString().padLeft(2, '0')}';
  }

  AddExpenseState copyWith({String? amountDigits}) {
    return AddExpenseState(amountDigits: amountDigits ?? this.amountDigits);
  }
}
