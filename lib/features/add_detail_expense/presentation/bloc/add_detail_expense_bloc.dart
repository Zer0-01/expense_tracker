import 'package:bloc/bloc.dart';

import '../../domain/entities/create_expense_input.dart';
import '../../domain/usecases/create_expense_usecase.dart';
import '../../domain/usecases/get_expense_categories_usecase.dart';
import 'add_detail_expense_event.dart';
import 'add_detail_expense_state.dart';

class AddDetailExpenseBloc
    extends Bloc<AddDetailExpenseEvent, AddDetailExpenseState> {
  AddDetailExpenseBloc({
    required int amountInCents,
    required GetExpenseCategoriesUseCase getExpenseCategoriesUseCase,
    required CreateExpenseUseCase createExpenseUseCase,
  }) : _amountInCents = amountInCents,
       _getExpenseCategoriesUseCase = getExpenseCategoriesUseCase,
       _createExpenseUseCase = createExpenseUseCase,
       super(AddDetailExpenseState()) {
    on<AddDetailExpenseInitialized>(_onInitialized);
    on<AddDetailExpenseTitleChanged>(_onTitleChanged);
    on<AddDetailExpenseCategoryChanged>(_onCategoryChanged);
    on<AddDetailExpenseOccurredOnChanged>(_onOccurredOnChanged);
    on<AddDetailExpenseNoteChanged>(_onNoteChanged);
    on<AddDetailExpenseSavePressed>(_onSavePressed);

    add(const AddDetailExpenseInitialized());
  }

  final int _amountInCents;
  final GetExpenseCategoriesUseCase _getExpenseCategoriesUseCase;
  final CreateExpenseUseCase _createExpenseUseCase;


  Future<void> _onInitialized(
    AddDetailExpenseInitialized event,
    Emitter<AddDetailExpenseState> emit,
  ) async {
    emit(
      state.copyWith(
        status: AddDetailExpenseStatus.loading,
        clearSubmissionMessage: true,
      ),
    );

    try {
      final categories = await _getExpenseCategoriesUseCase();
      emit(
        state.copyWith(
          status: AddDetailExpenseStatus.ready,
          categories: categories,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: AddDetailExpenseStatus.failure,
          submissionMessage: 'Unable to load categories right now.',
        ),
      );
    }
  }

  void _onTitleChanged(
    AddDetailExpenseTitleChanged event,
    Emitter<AddDetailExpenseState> emit,
  ) {
    emit(
      state.copyWith(
        title: event.title,
        showTitleError: false,
        status: AddDetailExpenseStatus.ready,
        clearSubmissionMessage: true,
      ),
    );
  }

  void _onCategoryChanged(
    AddDetailExpenseCategoryChanged event,
    Emitter<AddDetailExpenseState> emit,
  ) {
    emit(
      state.copyWith(
        selectedCategoryId: event.categoryId,
        setSelectedCategoryId: true,
        status: AddDetailExpenseStatus.ready,
        clearSubmissionMessage: true,
      ),
    );
  }

  void _onOccurredOnChanged(
    AddDetailExpenseOccurredOnChanged event,
    Emitter<AddDetailExpenseState> emit,
  ) {
    emit(
      state.copyWith(
        occurredOn: event.occurredOn,
        status: AddDetailExpenseStatus.ready,
        clearSubmissionMessage: true,
      ),
    );
  }

  void _onNoteChanged(
    AddDetailExpenseNoteChanged event,
    Emitter<AddDetailExpenseState> emit,
  ) {
    emit(
      state.copyWith(
        note: event.note,
        status: AddDetailExpenseStatus.ready,
        clearSubmissionMessage: true,
      ),
    );
  }

  Future<void> _onSavePressed(
    AddDetailExpenseSavePressed event,
    Emitter<AddDetailExpenseState> emit,
  ) async {
    final title = state.title.trim();
    final note = state.note.trim();

    if (title.isEmpty) {
      emit(
        state.copyWith(
          showTitleError: true,
          status: AddDetailExpenseStatus.ready,
          clearSubmissionMessage: true,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: AddDetailExpenseStatus.saving,
        showTitleError: false,
        clearSubmissionMessage: true,
      ),
    );

    try {
      await _createExpenseUseCase(
        CreateExpenseInput(
          title: title,
          amountInCents: _amountInCents,
          categoryId: state.selectedCategoryId,
          occurredOn: _normalizeDate(state.occurredOn),
          note: note.isEmpty ? null : note,
        ),
      );
      emit(
        state.copyWith(
          status: AddDetailExpenseStatus.success,
          submissionMessage: 'Expense saved successfully',
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: AddDetailExpenseStatus.failure,
          submissionMessage: 'Unable to save expense right now.',
        ),
      );
    }
  }

  DateTime _normalizeDate(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }
}
