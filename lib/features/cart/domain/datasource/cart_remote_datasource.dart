import 'package:housizy/features/cart/domain/models/cart_response_model.dart';
import 'package:housizy/features/cart/domain/models/cart_summary_model.dart';
import 'package:housizy/features/discover/domain/models/cart/update_cart_request_model.dart';

abstract class CartRemoteDatasource {
  Future<CartResponseModel> getCart();

  Future<CartResponseModel> updateCart({
    required UpdateCartRequestModel request,
  });

  Future<void> removeCartItem(String cartItemId);

  Future<CartResponseModel> updateCartInstructions({
    required Map<String, dynamic> body,
  });

  Future<String> placeOrder({required Map<String, dynamic> body});

  Future<CartSummaryModel> getCartSummary();
}
