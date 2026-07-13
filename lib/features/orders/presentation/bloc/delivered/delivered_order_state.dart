import 'package:equatable/equatable.dart';
import 'package:housizy/features/orders/domain/models/delivered/delivered_order_model.dart';

class DeliveredOrderState extends Equatable {
  final bool loading;
  final int rating;
  final DeliveredOrderModel? order;

  const DeliveredOrderState({
    this.loading = false,
    this.rating = 0,
    this.order,
  });

  DeliveredOrderState copyWith({
    bool? loading,
    int? rating,
    DeliveredOrderModel? order,
  }) {
    return DeliveredOrderState(
      loading: loading ?? this.loading,
      rating: rating ?? this.rating,
      order: order ?? this.order,
    );
  }

  @override
  List<Object?> get props => [loading, rating, order];
}
