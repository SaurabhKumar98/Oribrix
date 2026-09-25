import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/features/cart/domain/datasource/cart_remote_datasource.dart';
import 'package:housizy/features/cart/domain/models/cart_response_model.dart';
import 'package:housizy/features/cart/domain/models/cart_summary_model.dart';
import 'package:housizy/features/discover/domain/models/cart/update_cart_request_model.dart';

class CartRemoteDatasourceImpl implements CartRemoteDatasource {
  final ApiClient apiClient;

  CartRemoteDatasourceImpl(this.apiClient);

  @override
  Future<CartResponseModel> getCart() {
    return apiClient.get(
      url: ApiConstants.getCart,
      parser: CartResponseModel.fromJson,
    );
  }

  @override
  Future<CartResponseModel> updateCart({
    required UpdateCartRequestModel request,
  }) {
    return apiClient.patch(
      url: ApiConstants.updateCart,
      data: request.toJson(),
      parser: CartResponseModel.fromJson,
    );
  }

  @override
  Future<void> removeCartItem(String cartItemId) {
    return apiClient.deleteVoid(
      url: '${ApiConstants.removeItemFromCart}/$cartItemId',
    );
  }

  @override
  Future<CartResponseModel> updateCartInstructions({
    required Map<String, dynamic> body,
  }) async {
    return apiClient.patch(
      url: ApiConstants.updateCartCheckOut,
      data: body,
      parser: CartResponseModel.fromJson,
    );
  }

  @override
  Future<String> placeOrder({required Map<String, dynamic> body}) {
    return apiClient.post(
      url: ApiConstants.orders,
      data: body,
      parser: (json) => json['message'] as String,
    );
  }

  @override
  Future<CartSummaryModel> getCartSummary() async {
    return apiClient.get(
      url: ApiConstants.cartSummary,
      parser: (json) {
        final data = json['data'] as Map<String, dynamic>;

        return CartSummaryModel.fromJson(data);
      },
    );
  }
}
