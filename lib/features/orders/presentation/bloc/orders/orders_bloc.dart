import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/orders/domain/repository/orders/orders_repository.dart';
import 'package:housizy/features/orders/presentation/bloc/orders/orders_event.dart';
import 'package:housizy/features/orders/presentation/bloc/orders/orders_state.dart';

class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  final OrdersRepository repository;

  OrdersBloc(this.repository) : super(const OrdersState()) {
    on<OrdersInitialLoaded>(_onInitialLoaded);
    on<OrdersTabChanged>(_onTabChanged);
    on<OrderDetailsLoaded>(_onOrderDetailsLoaded);
  }

  Future<void> _onInitialLoaded(
    OrdersInitialLoaded event,
    Emitter<OrdersState> emit,
  ) async {
    await _loadOrders(emit, tabIndex: 0);
  }

  Future<void> _onTabChanged(
    OrdersTabChanged event,
    Emitter<OrdersState> emit,
  ) async {
    emit(
      state.copyWith(
        selectedTab: event.index,
        isLoading: true,
        errorMessage: '',
      ),
    );

    await _loadOrders(emit, tabIndex: event.index);
  }

  Future<void> _loadOrders(
    Emitter<OrdersState> emit, {
    required int tabIndex,
  }) async {
    try {
      emit(state.copyWith(isLoading: true, errorMessage: ''));

      final String? status = _getStatus(tabIndex);

      final response = await repository.getOrders(status: status ?? '');

      emit(state.copyWith(orders: response.data.orders, isLoading: false));
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          orders: [],
          errorMessage: e.toString(),
        ),
      );
    }
  }

  String? _getStatus(int index) {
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
        return null;
    }
  }

  // Future<void> _onInitialLoaded(
  //   OrdersInitialLoaded event,
  //   Emitter<OrdersState> emit,
  // ) async {
  //   emit(state.copyWith(isLoading: true));

  //   try {
  //     final orders = await repository.getOrders();

  //     emit(
  //       state.copyWith(
  //         isLoading: false,
  //         orders: orders.data.orders,
  //         oneTapOrders: [],
  //       ),
  //     );
  //   } catch (e) {
  //     emit(
  //       state.copyWith(
  //         isLoading: false,
  //         errorMessage: e.toString(),
  //         orders: const [],
  //         oneTapOrders: const [],
  //       ),
  //     );
  //   }
  // }

  Future<void> _onOrderDetailsLoaded(
    OrderDetailsLoaded event,
    Emitter<OrdersState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));

    try {
      final details = await repository.getOrderDetails(event.orderId);

      emit(state.copyWith(isLoading: false, orderDetails: details));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }
}
