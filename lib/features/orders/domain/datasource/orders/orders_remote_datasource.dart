import 'package:housizy/features/orders/domain/models/orders/one_tap_order_model.dart';
import 'package:housizy/features/orders/domain/models/orders/order_details_response_model.dart';
import 'package:housizy/features/orders/domain/models/orders/orders_response_model.dart';

abstract class OrdersRemoteDatasource {
  Future<OrdersResponseModel> getOrders({
    required String status,
    int page =1
  });

  Future<OrderDetailsResponseModel> getOrderDetails(String orderId);

  Future<List<OneTapOrderModel>> getOneTapOrders();
}
