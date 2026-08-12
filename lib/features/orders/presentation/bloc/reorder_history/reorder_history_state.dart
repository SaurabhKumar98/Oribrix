import 'package:equatable/equatable.dart';
import 'package:housizy/features/orders/domain/models/orders/orders_response_model.dart';

class ReorderHistoryState extends Equatable {
  final List<OrderModel> orders;
  final bool isLoading;
  final String errorMessage;

  final bool isReordering;
  final bool isReorderSuccess;

  const ReorderHistoryState({
    this.orders = const [],
    this.isLoading = false,
    this.errorMessage = '',
    this.isReordering = false,
    this.isReorderSuccess = false,
  });

  ReorderHistoryState copyWith({
    List<OrderModel>? orders,
    bool? isLoading,
    String? errorMessage,
    bool? isReordering,
    bool? isReorderSuccess,
  }) {
    return ReorderHistoryState(
      orders: orders ?? this.orders,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      isReordering: isReordering ?? this.isReordering,
      isReorderSuccess: isReorderSuccess ?? this.isReorderSuccess,
    );
  }

  @override
  List<Object> get props => [
    orders,
    isLoading,
    errorMessage,
    isReordering,
    isReorderSuccess,
  ];
}
