import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:stream_transform/stream_transform.dart';

import '../../domain/usecases/get_expense_list_categories_usecase.dart';
import '../../domain/usecases/get_expense_list_months_usecase.dart';
import '../../domain/usecases/get_expenses_usecase.dart';
import 'expense_list_event.dart';
import 'expense_list_state.dart';

const _paginationThrottleDuration = Duration(milliseconds: 500);
const _searchDebounceDuration = Duration(milliseconds: 300);

EventTransformer<E> debounce<E>(Duration duration) {
  return (events, mapper) {
    return events.debounce(duration).switchMap(mapper);
  };
}

EventTransformer<E> throttleDroppable<E>(Duration duration) {
  return (events, mapper) {
    return droppable<E>().call(events.throttle(duration), mapper);
  };
}

class ExpenseListBloc extends Bloc<ExpenseListEvent, ExpenseListState> {
  ExpenseListBloc(
    this._getExpensesUseCase,
    this._getExpenseListCategoriesUseCase,
    this._getExpenseListMonthsUseCase,
  ) : super(const ExpenseListState()) {
    on<ExpenseListRequested>(_onRequested);
    on<ExpenseListRetryRequested>(_onRequested);
    on<ExpenseListSearchChanged>(
      _onSearchChanged,
      transformer: debounce(_searchDebounceDuration),
    );
    on<ExpenseListCategoryChanged>(_onCategoryChanged);
    on<ExpenseListMonthChanged>(_onMonthChanged);
    on<ExpenseListNextPageRequested>(
      _onNextPageRequested,
      transformer: throttleDroppable(_paginationThrottleDuration),
    );
  }

  final GetExpensesUseCase _getExpensesUseCase;
  final GetExpenseListCategoriesUseCase _getExpenseListCategoriesUseCase;
  final GetExpenseListMonthsUseCase _getExpenseListMonthsUseCase;
  int _firstPageRequestId = 0;

  Future<void> _onRequested(
    ExpenseListEvent event,
    Emitter<ExpenseListState> emit,
  ) async {
    final requestId = ++_firstPageRequestId;
    final shouldPreserveVisibleContent =
        state.status == ExpenseListStatus.success;

    emit(
      state.copyWith(
        status:
            shouldPreserveVisibleContent
                ? ExpenseListStatus.success
                : ExpenseListStatus.loading,
        paginationStatus: GetPaginationListStatus.initial,
        clearErrorMessage: true,
      ),
    );

    try {
      final categories = await _getExpenseListCategoriesUseCase();
      final months = await _getExpenseListMonthsUseCase();
      if (requestId != _firstPageRequestId) {
        return;
      }

      final selectedMonth =
          state.selectedMonth ??
          (months.isEmpty ? null : months.first.monthStart);
      final paginated = await _getExpensesUseCase(
        searchQuery: state.searchQuery,
        categoryId: state.selectedCategoryId,
        month: selectedMonth,
        page: 1,
        limit: state.limit,
      );
      if (requestId != _firstPageRequestId) {
        return;
      }

      if (paginated.items.isEmpty && !state.hasActiveFilters) {
        emit(
          state.copyWith(
            status: ExpenseListStatus.empty,
            expenses: const [],
            availableCategories: categories,
            availableMonths: months,
            hasInitializedMonthFilter: true,
            selectedMonth: selectedMonth,
            page: 1,
            total: 0,
            hasReachedMax: true,
            paginationStatus: GetPaginationListStatus.success,
          ),
        );
        return;
      }

      emit(
        state.copyWith(
          status: ExpenseListStatus.success,
          expenses: paginated.items,
          availableCategories: categories,
          availableMonths: months,
          hasInitializedMonthFilter: true,
          selectedMonth: selectedMonth,
          page: paginated.page,
          limit: paginated.limit,
          total: paginated.total,
          hasReachedMax: paginated.items.length >= paginated.total,
          paginationStatus: GetPaginationListStatus.success,
        ),
      );
    } catch (error, stackTrace) {
      debugPrint(
        'ExpenseListBloc failed to load expenses: $error\n$stackTrace',
      );
      emit(
        state.copyWith(
          status: ExpenseListStatus.failure,
          errorMessage: 'Unable to load expenses right now.',
        ),
      );
    }
  }

  Future<void> _onSearchChanged(
    ExpenseListSearchChanged event,
    Emitter<ExpenseListState> emit,
  ) async {
    emit(state.copyWith(searchQuery: event.query));
    await _reloadFirstPage(emit);
  }

  Future<void> _onCategoryChanged(
    ExpenseListCategoryChanged event,
    Emitter<ExpenseListState> emit,
  ) async {
    emit(
      state.copyWith(
        selectedCategoryId: event.categoryId,
        clearSelectedCategoryId: event.categoryId == null,
      ),
    );
    await _reloadFirstPage(emit);
  }

  Future<void> _reloadFirstPage(Emitter<ExpenseListState> emit) async {
    final requestId = ++_firstPageRequestId;
    final shouldPreserveVisibleContent =
        state.status == ExpenseListStatus.success;

    emit(
      state.copyWith(
        status:
            shouldPreserveVisibleContent
                ? ExpenseListStatus.success
                : ExpenseListStatus.loading,
        page: 1,
        paginationStatus: GetPaginationListStatus.initial,
        clearErrorMessage: true,
      ),
    );

    try {
      final paginated = await _getExpensesUseCase(
        searchQuery: state.searchQuery,
        categoryId: state.selectedCategoryId,
        month: state.selectedMonth,
        page: 1,
        limit: state.limit,
      );
      if (requestId != _firstPageRequestId) {
        return;
      }

      emit(
        state.copyWith(
          status: ExpenseListStatus.success,
          expenses: paginated.items,
          page: paginated.page,
          limit: paginated.limit,
          total: paginated.total,
          hasReachedMax: paginated.items.length >= paginated.total,
          paginationStatus: GetPaginationListStatus.success,
        ),
      );
    } catch (error, stackTrace) {
      debugPrint(
        'ExpenseListBloc failed to reload expenses: $error\n$stackTrace',
      );
      emit(
        state.copyWith(
          status: ExpenseListStatus.failure,
          errorMessage: 'Unable to load expenses right now.',
        ),
      );
    }
  }

  Future<void> _onMonthChanged(
    ExpenseListMonthChanged event,
    Emitter<ExpenseListState> emit,
  ) async {
    emit(
      state.copyWith(
        selectedMonth: event.month,
        clearSelectedMonth: event.month == null,
        hasInitializedMonthFilter: true,
      ),
    );
    await _reloadFirstPage(emit);
  }

  Future<void> _onNextPageRequested(
    ExpenseListNextPageRequested event,
    Emitter<ExpenseListState> emit,
  ) async {
    if (state.status != ExpenseListStatus.success ||
        state.paginationStatus == GetPaginationListStatus.loading ||
        state.hasReachedMax) {
      return;
    }

    emit(
      state.copyWith(
        paginationStatus: GetPaginationListStatus.loading,
        clearErrorMessage: true,
      ),
    );

    final nextPage = state.page + 1;

    try {
      final paginated = await _getExpensesUseCase(
        searchQuery: state.searchQuery,
        categoryId: state.selectedCategoryId,
        month: state.selectedMonth,
        page: nextPage,
        limit: state.limit,
      );

      emit(
        state.copyWith(
          status: ExpenseListStatus.success,
          expenses: [...state.expenses, ...paginated.items],
          page: paginated.page,
          limit: paginated.limit,
          total: paginated.total,
          hasReachedMax:
              [...state.expenses, ...paginated.items].length >= paginated.total,
          paginationStatus: GetPaginationListStatus.success,
        ),
      );
    } catch (error, stackTrace) {
      debugPrint(
        'ExpenseListBloc failed to load next page: $error\n$stackTrace',
      );
      emit(
        state.copyWith(
          status: ExpenseListStatus.success,
          paginationStatus: GetPaginationListStatus.failure,
          errorMessage: 'Unable to load expenses right now.',
        ),
      );
    }
  }
}
