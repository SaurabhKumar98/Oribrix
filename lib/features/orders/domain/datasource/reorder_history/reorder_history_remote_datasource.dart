import 'package:housizy/core/shared/models/general_model.dart';
import 'package:housizy/features/orders/domain/models/orders/orders_response_model.dart';

abstract class ReorderHistoryRemoteDatasource {
  Future<OrdersResponseModel> getReorderHistory({
    required String status,
    required int page
  });

  Future<GeneralModel> reOrder({
    required String orderId
  });
}
