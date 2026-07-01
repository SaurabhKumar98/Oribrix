import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/orders/domain/models/orders/one_tap_order_model.dart';
import 'package:housizy/features/orders/domain/models/orders/order_model.dart';
import 'package:housizy/features/orders/domain/repository/orders/orders_repository.dart';
import 'orders_event.dart';
import 'orders_state.dart';

class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  final OrdersRepository repository;

  OrdersBloc(this.repository) : super(const OrdersState()) {
    on<OrdersInitialLoaded>(_onInitialLoaded);

    on<OrdersTabChanged>((event, emit) {
      emit(state.copyWith(selectedTab: event.index));
    });
  }

  Future<void> _onInitialLoaded(
    OrdersInitialLoaded event,
    Emitter<OrdersState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));

    await Future.delayed(const Duration(milliseconds: 200));

    emit(
      state.copyWith(
        isLoading: false,

        orders: [
          const OrderModel(
            orderId: '#HZ1024',
            site: 'Whitefield Site',
            amount: '₹48,000',
            status: 'In Transit',
            isDelivered: false,
          ),

          const OrderModel(
            orderId: '#HZ1025',
            site: 'Sarjapur Site',
            amount: '₹22,500',
            status: 'Delivered',
            isDelivered: true,
          ),

          const OrderModel(
            orderId: '#HZ1026',
            site: 'Electronic City',
            amount: '₹76,300',
            status: 'Processing',
            isDelivered: false,
          ),
        ],

        oneTapOrders: [
          OneTapOrderModel(
            title: 'Slab casting kit',
            items: '4 items',
            price: '₹48,500',

            products: const [
              'UltraTech PPC × 50 bags',
              'TATA Tiscon 12mm × 1 ton',
              '20mm Jelly × 2 tons',
              'M-Sand × 3 tons',
            ],
          ),

          OneTapOrderModel(
            title: 'Brickwork day-pack',
            items: '3 items',
            price: '₹18,200',

            products: const [
              'ACC Cement × 25 bags',
              'Clay Bricks × 1500',
              'River Sand × 2 tons',
            ],
          ),

          OneTapOrderModel(
            title: 'Plastering pack',
            items: '3 items',
            price: '₹11,400',

            products: const [
              'JK Cement × 20 bags',
              'M-Sand × 1.5 tons',
              'Wall Putty × 5 bags',
            ],
          ),
        ],
      ),
    );
  }
}
