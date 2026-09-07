import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/core/shared/models/general_model.dart';
import 'package:housizy/features/orders/domain/datasource/reorder_history/reorder_history_remote_datasource.dart';
import 'package:housizy/features/orders/domain/models/orders/orders_response_model.dart';

class ReorderHistoryRemoteDatasourceImpl
    implements ReorderHistoryRemoteDatasource {
  final ApiClient apiClient;
  ReorderHistoryRemoteDatasourceImpl(this.apiClient);
  @override
  Future<OrdersResponseModel> getReorderHistory({
    required String status,
    required int page,
  }) async {
    return apiClient.get(
      url: ApiConstants.orders,
      queryParameters: {'status': status, 'page': page, 'limit': 10},
      parser: OrdersResponseModel.fromJson,
    );
  }

  @override
  Future<GeneralModel> reOrder({required String orderId}) {
    final url = "${ApiConstants.orders}/$orderId/reorder";

    return apiClient.post(url: url, parser: GeneralModel.fromJson);
  }
}
