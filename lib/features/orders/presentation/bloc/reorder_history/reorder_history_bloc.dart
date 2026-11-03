import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/orders/domain/repository/reorder_history/reorder_history_repository.dart';
import 'package:housizy/features/orders/presentation/bloc/reorder_history/reorder_history_event.dart';
import 'package:housizy/features/orders/presentation/bloc/reorder_history/reorder_history_state.dart';

class ReorderHistoryBloc
    extends Bloc<ReorderHistoryEvent, ReorderHistoryState> {
  final ReorderHistoryRepository repository;

  ReorderHistoryBloc(this.repository) : super(const ReorderHistoryState()) {
    on<LoadReorderHistory>(_onInitialLoaded);
    on<ReOrder>(_onReOrder);
    on<ReOrdersLoadMore>(_onLoadMore);
  }

 Future<void> _onReOrder(
  ReOrder event,
  Emitter<ReorderHistoryState> emit,
) async {
  // ignore taps while another reorder is running
  if (state.isReordering) return;

  emit(
    state.copyWith(
      isReordering: true,
      reorderingOrderId: event.orderId,
      isReorderSuccess: false, // reset so the listener fires again next time
      errorMessage: '',
    ),
  );

  try {
    final response = await repository.reOrder(orderId: event.orderId);

    emit(
      state.copyWith(
        isReordering: false,
        reorderingOrderId: '',
        isReorderSuccess: response.success,
        errorMessage: '',
      ),
    );
  } catch (e) {
    emit(
      state.copyWith(
        isReordering: false,
        reorderingOrderId: '',
        isReorderSuccess: false,
        errorMessage: e.toString(),
      ),
    );
  }
}
  Future<void> _onInitialLoaded(
    LoadReorderHistory event,
    Emitter<ReorderHistoryState> emit,
  ) async {
    await _loadReOrders(
      emit,
      page: 1,
      isInitialLoad: true,
      isRefresh: event.isRefresh && state.orders.isNotEmpty,
    );
  }

  Future<void> _loadReOrders(
    Emitter<ReorderHistoryState> emit, {
    required int page,
    required bool isInitialLoad,
    bool isRefresh = false,
  }) async {
    try {
      if (isRefresh) {
        emit(state.copyWith(errorMessage: ''));
      } else if (isInitialLoad) {
        emit(state.copyWith(isLoading: true, errorMessage: ''));
      } else {
        emit(state.copyWith(isPaginationLoading: true, errorMessage: ''));
      }

      final response = await repository.getReorderHistory(
        status: 'Delivered',
        page: page,
      );

      final newOrders = response.data.orders;

      final pagination = response.data.pagination;

      final bool hasMore = pagination.page < pagination.totalPages;

      if (isInitialLoad || isRefresh) {
        emit(
          state.copyWith(
            isLoading: false,
            orders: newOrders,
            page: page,
            hasMore: hasMore,
            isPaginationLoading: false,
            errorMessage: '',
          ),
        );
      } else {
        emit(
          state.copyWith(
            isLoading: false,
            orders: [...state.orders, ...newOrders],
            page: page,
            hasMore: hasMore,
            isPaginationLoading: false,
            errorMessage: '',
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          isPaginationLoading: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onLoadMore(
    ReOrdersLoadMore event,
    Emitter<ReorderHistoryState> emit,
  ) async {
    if (state.isPaginationLoading || !state.hasMore) {
      return;
    }

    final nextPage = state.page + 1;

    await _loadReOrders(emit, page: nextPage, isInitialLoad: false);
  }
}
