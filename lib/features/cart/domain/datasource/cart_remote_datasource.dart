import 'package:housizy/features/cart/domain/models/cart_item_model.dart';

abstract class CartRemoteDatasource {
  Future<List<CartItemModel>> getCartItems();
}
