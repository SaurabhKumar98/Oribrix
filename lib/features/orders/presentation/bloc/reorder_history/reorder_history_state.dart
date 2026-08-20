import 'package:equatable/equatable.dart';
import 'package:housizy/features/orders/domain/models/orders/orders_response_model.dart';

class ReorderHistoryState extends Equatable {
  final List<OrderModel> orders;
  final bool isLoading;
  final String errorMessage;

  final bool isReordering;
  final bool isReorderSuccess;

  final int page;
  final bool hasMore;
  final bool isPaginationLoading;

  const ReorderHistoryState({
    this.orders = const [],
    this.isLoading = false,
    this.errorMessage = '',
    this.isReordering = false,
    this.isReorderSuccess = false,

    this.page = 1,
    this.hasMore = true,
    this.isPaginationLoading = false,
  });

  ReorderHistoryState copyWith({
    List<OrderModel>? orders,
    bool? isLoading,
    String? errorMessage,
    bool? isReordering,
    bool? isReorderSuccess,

    int? page,
    bool? hasMore,
    bool? isPaginationLoading,
  }) {
    return ReorderHistoryState(
      orders: orders ?? this.orders,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      isReordering: isReordering ?? this.isReordering,
      isReorderSuccess: isReorderSuccess ?? this.isReorderSuccess,

      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isPaginationLoading: isPaginationLoading ?? this.isPaginationLoading,
    );
  }

  @override
  List<Object> get props => [
    orders,
    isLoading,
    errorMessage,
    isReordering,
    isReorderSuccess,

    page,
    hasMore,
    isPaginationLoading,
  ];
}
