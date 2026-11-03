import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/orders/domain/repository/orders/orders_repository.dart';
import 'package:housizy/features/orders/presentation/bloc/orders/orders_event.dart';
import 'package:housizy/features/orders/presentation/bloc/orders/orders_state.dart';

class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  final OrdersRepository repository;

  OrdersBloc(this.repository) : super(const OrdersState()) {
    on<OrdersInitialLoaded>(_onInitialLoaded);
    on<OrdersTabChanged>(_onTabChanged);
    on<OrdersLoadMore>(_onLoadMore);
    on<OrderDetailsLoaded>(_onOrderDetailsLoaded);
    on<OrdersRefreshed>(_onRefreshed);
  }

  Future<void> _onRefreshed(
    OrdersRefreshed event,
    Emitter<OrdersState> emit,
  ) async {
    await _loadOrders(
      emit,
      tabIndex: state.selectedTab,
      page: 1,
      isInitialLoad: true,
    );
  }

  Future<void> _onInitialLoaded(
    OrdersInitialLoaded event,
    Emitter<OrdersState> emit,
  ) async {
    await _loadOrders(emit, tabIndex: 0, page: 1, isInitialLoad: true);
  }

  Future<void> _onTabChanged(
    OrdersTabChanged event,
    Emitter<OrdersState> emit,
  ) async {
    emit(
      state.copyWith(
        selectedTab: event.index,
        orders: const [],
        page: 1,
        hasMore: true,
        isLoading: true,
        isPaginationLoading: false,
        clearError: true,
      ),
    );

    await _loadOrders(
      emit,
      tabIndex: event.index,
      page: 1,
      isInitialLoad: true,
    );
  }

  Future<void> _loadOrders(
    Emitter<OrdersState> emit, {
    required int tabIndex,
    required int page,
    required bool isInitialLoad,
  }) async {
    try {
      if (isInitialLoad) {
        emit(state.copyWith(isLoading: true, clearError: true));
      } else {
        emit(state.copyWith(isPaginationLoading: true, clearError: true));
      }

      final String status = _getStatus(tabIndex);

      final response = await repository.getOrders(status: status, page: page);

      final newOrders = response.data.orders;

      final pagination = response.data.pagination;

      final bool hasMore = pagination.page < pagination.totalPages;

      if (isInitialLoad) {
        emit(
          state.copyWith(
            isLoading: false,
            orders: newOrders,
            page: page,
            hasMore: hasMore,
            isPaginationLoading: false,
            clearError: true,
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
            clearError: true,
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
    OrdersLoadMore event,
    Emitter<OrdersState> emit,
  ) async {
    if (state.isPaginationLoading || !state.hasMore) {
      return;
    }

    final nextPage = state.page + 1;

    await _loadOrders(
      emit,
      tabIndex: state.selectedTab,
      page: nextPage,
      isInitialLoad: false,
    );
  }

  String _getStatus(int index) {
    switch (index) {
      case 0:
        return '';

      case 1:
        return 'Active';

      case 2:
        return 'Delivered';

      case 3:
        return 'Cancelled';

      default:
        return '';
    }
  }

  Future<void> _onOrderDetailsLoaded(
    OrderDetailsLoaded event,
    Emitter<OrdersState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));

    try {
      final details = await repository.getOrderDetails(event.orderId);

      emit(
        state.copyWith(
          isLoading: false,
          orderDetails: details,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }
}
