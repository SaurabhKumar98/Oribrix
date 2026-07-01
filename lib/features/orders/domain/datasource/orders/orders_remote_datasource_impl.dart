import 'package:housizy/features/orders/domain/datasource/orders/orders_remote_datasource.dart';
import 'package:housizy/features/orders/domain/models/orders/order_model.dart';
import 'package:housizy/features/orders/domain/models/orders/one_tap_order_model.dart';

class OrdersRemoteDatasourceImpl implements OrdersRemoteDatasource {
  @override
  Future<List<OrderModel>> getOrders() async {
    await Future.delayed(const Duration(milliseconds: 400));

    return const [
      OrderModel(
        orderId: 'HZ-88421',
        site: 'Site B-12',
        amount: '₹46,551',
        status: 'In transit',
        isDelivered: false,
      ),

      OrderModel(
        orderId: 'HZ-88420',
        site: 'Site B-12',
        amount: '₹22,400',
        status: 'Out for delivery',
        isDelivered: false,
      ),

      OrderModel(
        orderId: 'HZ-88418',
        site: 'Site A-04',
        amount: '₹12,200',
        status: 'Delivered',
        isDelivered: true,
      ),

      OrderModel(
        orderId: 'HZ-88402',
        site: 'Site B-12',
        amount: '₹88,900',
        status: 'Delivered',
        isDelivered: true,
      ),
    ];
  }

  @override
  Future<List<OneTapOrderModel>> getOneTapOrders() async {
    await Future.delayed(const Duration(milliseconds: 300));

    return const [
      OneTapOrderModel(
        title: 'Slab casting kit',
        items: '4 items',
        price: '₹48,500',

        products: [
          'UltraTech PPC × 50 bags',
          'TATA Tiscon 12mm × 1 ton',
          '20mm Jelly × 2 tons',
          'M-Sand × 3 tons',
        ],
      ),

      OneTapOrderModel(
        title: 'Brickwork day-pack',
        items: '3 items',
        price: '₹18,200',

        products: [
          'ACC Cement × 25 bags',
          'Clay Bricks × 1500',
          'River Sand × 2 tons',
        ],
      ),

      OneTapOrderModel(
        title: 'Plastering pack',
        items: '3 items',
        price: '₹11,400',

        products: [
          'JK Cement × 20 bags',
          'M-Sand × 1.5 tons',
          'Wall Putty × 5 bags',
        ],
      ),
    ];
  }
}
