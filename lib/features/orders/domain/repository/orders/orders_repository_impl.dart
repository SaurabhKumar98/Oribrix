import 'package:housizy/features/orders/domain/datasource/orders/orders_remote_datasource.dart';
import 'package:housizy/features/orders/domain/models/orders/one_tap_order_model.dart';
import 'package:housizy/features/orders/domain/models/orders/order_details_response_model.dart';
import 'package:housizy/features/orders/domain/models/orders/orders_response_model.dart';
import 'package:housizy/features/orders/domain/repository/orders/orders_repository.dart';

class OrdersRepositoryImpl implements OrdersRepository {
  final OrdersRemoteDatasource remoteDatasource;

  OrdersRepositoryImpl(this.remoteDatasource);

  @override
  Future<OrdersResponseModel> getOrders({
    required String status,
    int page = 1,
  }) async {
    return remoteDatasource.getOrders(status: status, page: page);
  }

  @override
  Future<OrderDetailsResponseModel> getOrderDetails(String orderId) {
    return remoteDatasource.getOrderDetails(orderId);
  }

  @override
  Future<List<OneTapOrderModel>> getOneTapOrders() async {
    return await remoteDatasource.getOneTapOrders();
  }
}
