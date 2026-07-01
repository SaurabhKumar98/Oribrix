import 'package:housizy/features/cart/domain/datasource/cart_remote_datasource.dart';
import 'package:housizy/features/cart/domain/models/cart_item_model.dart';

class CartRemoteDatasourceImpl implements CartRemoteDatasource {
  @override
  Future<List<CartItemModel>> getCartItems() async {
    await Future.delayed(const Duration(milliseconds: 300));

    return [
      const CartItemModel(
        id: 1,
        title: 'UltraTech PPC',
        subtitle: '43 Grade · 50kg',
        image: 'assets/images/cement.png',
        site: 'Site B-12',
        quantity: 50,
        price: '385',
      ),

      const CartItemModel(
        id: 2,
        title: 'TMT Steel Bar',
        subtitle: '12mm · 10m',
        image: 'assets/images/steel.png',
        site: 'Site B-12',
        quantity: 1,
        price: '56,200',
      ),

      const CartItemModel(
        id: 3,
        title: 'Red Bricks',
        subtitle: 'First Class · 500pcs',
        image: 'assets/images/bricks.png',
        site: 'Site A-04',
        quantity: 2,
        price: '6,550',
      ),
    ];
  }
}
