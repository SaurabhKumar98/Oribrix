import 'package:housizy/features/orders/domain/models/delivered/delivered_order_response_model.dart';
import 'package:housizy/features/orders/domain/models/delivered/ratings_submit_model.dart';

abstract class DeliveredOrderRemoteDatasource {
  Future<DeliveredOrderResponseModel> getDeliveredOrder({
    required String orderId,
  });

  Future<void> submitRatings({
    required RatingSubmitModel request,
    required String orderId,
  });
}
