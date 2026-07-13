import 'package:housizy/features/orders/domain/datasource/delivered/delivered_order_remote_datasource.dart';
import 'package:housizy/features/orders/domain/models/delivered/delivered_order_model.dart';

class DeliveredOrderRemoteDatasourceImpl
    implements DeliveredOrderRemoteDatasource {
  @override
  Future<DeliveredOrderModel> getDeliveredOrder() async {
    await Future.delayed(const Duration(milliseconds: 300));

    return const DeliveredOrderModel(
      orderId: '#HZ-88421',
      deliveredTime: 'Delivered in 58 min',
      deliveredDate: '14 Nov · 10:58 AM · 2 min ahead of SLA',
      invoiceTitle: 'GST Invoice INV-88421',
      invoiceSubtitle: 'PDF · ₹46,551 · 18% GST',
      referralCode: 'RAMESH500',
    );
  }
}
