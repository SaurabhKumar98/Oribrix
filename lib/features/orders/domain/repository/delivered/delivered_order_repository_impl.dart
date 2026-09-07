import 'package:housizy/features/orders/domain/datasource/delivered/delivered_order_remote_datasource.dart';
import 'package:housizy/features/orders/domain/models/delivered/delivered_order_response_model.dart';
import 'package:housizy/features/orders/domain/models/delivered/ratings_submit_model.dart';
import 'package:housizy/features/orders/domain/repository/delivered/delivered_order_repository.dart';

class DeliveredOrderRepositoryImpl implements DeliveredOrderRepository {
  final DeliveredOrderRemoteDatasource datasource;

  DeliveredOrderRepositoryImpl(this.datasource);

  @override
  Future<DeliveredOrderResponseModel> getDeliveredOrder({
    required String orderId,
  }) {
    return datasource.getDeliveredOrder(orderId: orderId);
  }

  @override
  Future<void> submitRatings({
    required RatingSubmitModel request,
    required String orderId,
  }) {
    return datasource.submitRatings(request: request, orderId: orderId);
  }
}
