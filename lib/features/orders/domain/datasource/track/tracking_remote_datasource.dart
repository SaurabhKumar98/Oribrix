import 'package:housizy/core/shared/models/general_model.dart';
import 'package:housizy/features/orders/domain/models/track/order_tracking_response_model.dart';

abstract class TrackingRemoteDatasource {
  Future<OrderTrackingResponseModel> getOrderTrackingDetails({
    required String orderId,
  });

  Future<GeneralModel> cancelOrder({
    required String orderId,
    required String reason,
    required String shipmentId,
  });
}