import 'package:equatable/equatable.dart';
import 'package:housizy/features/orders/domain/models/orders/one_tap_order_model.dart';
import 'package:housizy/features/orders/domain/models/orders/order_model.dart';

class OrdersState extends Equatable {
  final bool isLoading;

  final int selectedTab;

  final List<OrderModel> orders;

  final List<OneTapOrderModel> oneTapOrders;

  const OrdersState({
    this.isLoading = false,
    this.selectedTab = 0,
    this.orders = const [],
    this.oneTapOrders = const [],
  });

  OrdersState copyWith({
    bool? isLoading,
    int? selectedTab,
    List<OrderModel>? orders,
    List<OneTapOrderModel>? oneTapOrders,
  }) {
    return OrdersState(
      isLoading: isLoading ?? this.isLoading,
      selectedTab: selectedTab ?? this.selectedTab,
      orders: orders ?? this.orders,
      oneTapOrders: oneTapOrders ?? this.oneTapOrders,
    );
  }

  @override
  List<Object?> get props => [isLoading, selectedTab, orders, oneTapOrders];
}
