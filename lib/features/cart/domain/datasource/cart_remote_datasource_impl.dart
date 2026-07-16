import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/features/cart/domain/datasource/cart_remote_datasource.dart';
import 'package:housizy/features/cart/domain/models/cart_response_model.dart';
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
}