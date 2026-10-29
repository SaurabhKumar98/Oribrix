import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/core/shared/models/general_model.dart';
import 'package:housizy/features/orders/domain/datasource/track/tracking_remote_datasource.dart';
import 'package:housizy/features/orders/domain/models/track/order_tracking_response_model.dart';

class TrackingRemoteDatasourceImpl implements TrackingRemoteDatasource {
  final ApiClient apiClient;

  TrackingRemoteDatasourceImpl(this.apiClient);

  @override
  Future<OrderTrackingResponseModel> getOrderTrackingDetails({
    required String orderId,
  }) {
    final url = "${ApiConstants.orders}/$orderId/tracking";

    return apiClient.get(url: url, parser: OrderTrackingResponseModel.fromJson);
  }

 @override
Future<GeneralModel> cancelOrder({
  required String orderId,
  required String reason,
  required String shipmentId,
}) {
  final url = "${ApiConstants.orders}/$orderId/cancel";

  return apiClient.post(
    url: url,
    data: {"reason": reason, "shipmentId": shipmentId},
    parser: GeneralModel.fromJson,
  );
}
}