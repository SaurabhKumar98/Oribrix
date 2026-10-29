import 'package:housizy/core/shared/models/general_model.dart';
import 'package:housizy/features/orders/domain/datasource/track/tracking_remote_datasource.dart';
import 'package:housizy/features/orders/domain/models/track/order_tracking_response_model.dart';
import 'package:housizy/features/orders/domain/repository/track/tracking_repository.dart';
class TrackingRepositoryImpl implements TrackingRepository {
  final TrackingRemoteDatasource datasource;

  TrackingRepositoryImpl(this.datasource);

  @override
  Future<OrderTrackingResponseModel> getOrderTrackingDetails({
    required String orderId,
  }) {
    return datasource.getOrderTrackingDetails(orderId: orderId);
  }

  @override
  Future<GeneralModel> cancelOrder({
    required String orderId,
    required String reason,
    required String shipmentId,
  }) {
    return datasource.cancelOrder(
      orderId: orderId,
      reason: reason,
      shipmentId: shipmentId,
    );
  }
}