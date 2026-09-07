import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/features/orders/domain/datasource/delivered/delivered_order_remote_datasource.dart';
import 'package:housizy/features/orders/domain/models/delivered/delivered_order_response_model.dart';
import 'package:housizy/features/orders/domain/models/delivered/ratings_submit_model.dart';

class DeliveredOrderRemoteDatasourceImpl
    implements DeliveredOrderRemoteDatasource {
  final ApiClient apiClient;

  DeliveredOrderRemoteDatasourceImpl(this.apiClient);
  @override
  Future<DeliveredOrderResponseModel> getDeliveredOrder({
    required String orderId,
  }) async {
    final url = "${ApiConstants.orders}/$orderId/delivered-details";
    return apiClient.get(
      url: url,
      parser: DeliveredOrderResponseModel.fromJson,
    );
  }

  @override
  Future<void> submitRatings({
    required RatingSubmitModel request,
    required String orderId,
  }) {
    final url = "${ApiConstants.orders}/$orderId/rate";
    return apiClient.postVoid(url: url, data: request.toJson());
  }
}
