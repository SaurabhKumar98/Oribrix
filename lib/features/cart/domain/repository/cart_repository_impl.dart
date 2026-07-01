import 'package:housizy/features/cart/domain/datasource/cart_remote_datasource.dart';
import 'package:housizy/features/cart/domain/models/cart_item_model.dart';
import 'package:housizy/features/cart/domain/repository/cart_repository.dart';

class CartRepositoryImpl implements CartRepository {
  final CartRemoteDatasource remoteDatasource;

  CartRepositoryImpl(this.remoteDatasource);

  @override
  Future<List<CartItemModel>> getCartItems() {
    return remoteDatasource.getCartItems();
  }
}
