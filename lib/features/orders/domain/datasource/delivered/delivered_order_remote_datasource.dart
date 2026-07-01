import 'package:housizy/features/orders/domain/models/delivered/delivered_order_model.dart';

abstract class DeliveredOrderRemoteDatasource {
  Future<DeliveredOrderModel> getDeliveredOrder();
}
