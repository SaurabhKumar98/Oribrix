import 'package:housizy/features/orders/domain/datasource/orders/orders_remote_datasource.dart';
import 'package:housizy/features/orders/domain/models/orders/order_model.dart';
import 'package:housizy/features/orders/domain/models/orders/one_tap_order_model.dart';
import 'package:housizy/features/orders/domain/repository/orders/orders_repository.dart';

class OrdersRepositoryImpl implements OrdersRepository {
  final OrdersRemoteDatasource remoteDatasource;

  OrdersRepositoryImpl(this.remoteDatasource);

  @override
  Future<List<OrderModel>> getOrders() async {
    return await remoteDatasource.getOrders();
  }

  @override
  Future<List<OneTapOrderModel>> getOneTapOrders() async {
    return await remoteDatasource.getOneTapOrders();
  }
}
