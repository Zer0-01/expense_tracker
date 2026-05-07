import 'package:bloc/bloc.dart';

import 'add_expense_event.dart';
import 'add_expense_state.dart';

class AddExpenseBloc extends Bloc<AddExpenseEvent, AddExpenseState> {
  AddExpenseBloc() : super(const AddExpenseState()) {
    on<AddExpenseKeyPressed>(_onKeyPressed);
  }

  void _onKeyPressed(
    AddExpenseKeyPressed event,
    Emitter<AddExpenseState> emit,
  ) {
    if (event.value == 'backspace') {
      if (state.amountDigits.isEmpty) {
        return;
      }

      emit(
        state.copyWith(
          amountDigits: state.amountDigits.substring(
            0,
            state.amountDigits.length - 1,
          ),
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        amountDigits: '${state.amountDigits}${event.value}',
      ),
    );
  }
}
