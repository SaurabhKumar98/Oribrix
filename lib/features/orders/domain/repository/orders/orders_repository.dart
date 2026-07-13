import 'package:housizy/features/orders/domain/models/orders/order_model.dart';
import 'package:housizy/features/orders/domain/models/orders/one_tap_order_model.dart';

abstract class OrdersRepository {
  Future<List<OrderModel>> getOrders();

  Future<List<OneTapOrderModel>> getOneTapOrders();
}
