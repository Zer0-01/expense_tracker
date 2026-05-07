import '../../domain/entities/expense_category_option.dart';

enum AddDetailExpenseStatus {
  initial,
  loading,
  success,
  failure,
  ready,
  saving,
}

enum GetCategoriesStatus { initial, loading, success, failure }

final class AddDetailExpenseState {
  AddDetailExpenseState({
    this.status = AddDetailExpenseStatus.initial,
    this.categories = const <ExpenseCategoryOption>[],
    this.title = '',
    this.note = '',
    DateTime? occurredOn,
    this.selectedCategoryId,
    this.showTitleError = false,
    this.submissionMessage,
  }) : occurredOn = occurredOn ?? DateTime.now();

  final AddDetailExpenseStatus status;
  final List<ExpenseCategoryOption> categories;
  final String title;
  final String note;
  final DateTime occurredOn;
  final int? selectedCategoryId;
  final bool showTitleError;
  final String? submissionMessage;

  bool get isSaving => status == AddDetailExpenseStatus.saving;

  bool get isReady => status == AddDetailExpenseStatus.ready;

  AddDetailExpenseState copyWith({
    AddDetailExpenseStatus? status,
    List<ExpenseCategoryOption>? categories,
    String? title,
    String? note,
    DateTime? occurredOn,
    int? selectedCategoryId,
    bool setSelectedCategoryId = false,
    bool? showTitleError,
    String? submissionMessage,
    bool clearSubmissionMessage = false,
  }) {
    return AddDetailExpenseState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      title: title ?? this.title,
      note: note ?? this.note,
      occurredOn: occurredOn ?? this.occurredOn,
      selectedCategoryId:
          setSelectedCategoryId ? selectedCategoryId : this.selectedCategoryId,
      showTitleError: showTitleError ?? this.showTitleError,
      submissionMessage:
          clearSubmissionMessage
              ? null
              : submissionMessage ?? this.submissionMessage,
    );
  }
}
