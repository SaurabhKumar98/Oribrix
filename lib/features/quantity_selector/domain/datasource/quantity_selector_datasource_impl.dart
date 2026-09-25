import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/features/discover/domain/models/cart/cart_change_response_model.dart';
import 'package:housizy/features/discover/domain/models/cart/update_cart_request_model.dart';
import 'package:housizy/features/quantity_selector/domain/datasource/quantity_selector_datasource.dart';

class QuantitySelectorDatasourceImpl implements QuantitySelectorDatasource {
  final ApiClient apiClient;
  QuantitySelectorDatasourceImpl(this.apiClient);

  @override
  Future<CartResponseModel> updateCart({
    required UpdateCartRequestModel request,
  }) async {
    return await apiClient.patch(
      url: ApiConstants.updateCart,
      data: request.toJson(),
      parser: CartResponseModel.fromJson,
    );
  }
}
