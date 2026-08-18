import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/features/orders/domain/datasource/orders/orders_remote_datasource.dart';
import 'package:housizy/features/orders/domain/models/orders/one_tap_order_model.dart';
import 'package:housizy/features/orders/domain/models/orders/order_details_response_model.dart';
import 'package:housizy/features/orders/domain/models/orders/orders_response_model.dart';

class OrdersRemoteDatasourceImpl implements OrdersRemoteDatasource {
  final ApiClient _apiClient;

  OrdersRemoteDatasourceImpl(this._apiClient);

  @override
  Future<OrdersResponseModel> getOrders({
    required String status,
    int page = 1,
  }) async {
    return _apiClient.get(
      url: ApiConstants.orders,
      queryParameters: status.isNotEmpty
          ? {'status': status, 'page': page, 'limit': 10}
          : {'page': page, 'limit': 10},
      parser: OrdersResponseModel.fromJson,
    );
  }

  @override
  Future<OrderDetailsResponseModel> getOrderDetails(String orderId) {
    return _apiClient.get(
      url: '${ApiConstants.orders}/$orderId',
      parser: OrderDetailsResponseModel.fromJson,
    );
  }

  @override
  Future<List<OneTapOrderModel>> getOneTapOrders() async {
    await Future.delayed(const Duration(milliseconds: 300));

    return const [
      // OneTapOrderModel(
      //   title: 'Slab casting kit',
      //   items: '4 items',
      //   price: '₹48,500',

      //   products: [
      //     'UltraTech PPC × 50 bags',
      //     'TATA Tiscon 12mm × 1 ton',
      //     '20mm Jelly × 2 tons',
      //     'M-Sand × 3 tons',
      //   ],
      // ),

      // OneTapOrderModel(
      //   title: 'Brickwork day-pack',
      //   items: '3 items',
      //   price: '₹18,200',

      //   products: [
      //     'ACC Cement × 25 bags',
      //     'Clay Bricks × 1500',
      //     'River Sand × 2 tons',
      //   ],
      // ),

      // OneTapOrderModel(
      //   title: 'Plastering pack',
      //   items: '3 items',
      //   price: '₹11,400',

      //   products: [
      //     'JK Cement × 20 bags',
      //     'M-Sand × 1.5 tons',
      //     'Wall Putty × 5 bags',
      //   ],
      // ),
    ];
  }
}
