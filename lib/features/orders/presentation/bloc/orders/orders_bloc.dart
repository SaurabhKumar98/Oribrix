import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/orders/domain/repository/orders/orders_repository.dart';
import 'package:housizy/features/orders/presentation/bloc/orders/orders_event.dart';
import 'package:housizy/features/orders/presentation/bloc/orders/orders_state.dart';

class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  final OrdersRepository repository;

  OrdersBloc(this.repository) : super(const OrdersState()) {
    on<OrdersInitialLoaded>(_onInitialLoaded);

    on<OrdersTabChanged>((event, emit) {
      emit(state.copyWith(selectedTab: event.index));
    });
    on<OrderDetailsLoaded>(_onOrderDetailsLoaded);
  }

  Future<void> _onInitialLoaded(
    OrdersInitialLoaded event,
    Emitter<OrdersState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));

    try {
      final orders = await repository.getOrders();

      emit(
        state.copyWith(
          isLoading: false,
          orders: orders.data.orders,
          oneTapOrders: [],
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: e.toString(),
          orders: const [],
          oneTapOrders: const [],
        ),
      );
    }
  }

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
