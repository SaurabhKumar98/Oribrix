import 'package:housizy/features/orders/domain/datasource/delivered/delivered_order_remote_datasource.dart';
import 'package:housizy/features/orders/domain/models/delivered/delivered_order_model.dart';
import 'package:housizy/features/orders/domain/repository/delivered/delivered_order_repository.dart';

class DeliveredOrderRepositoryImpl implements DeliveredOrderRepository {
  final DeliveredOrderRemoteDatasource datasource;

  DeliveredOrderRepositoryImpl(this.datasource);

  @override
  Future<DeliveredOrderModel> getDeliveredOrder() {
    return datasource.getDeliveredOrder();
  }
}
