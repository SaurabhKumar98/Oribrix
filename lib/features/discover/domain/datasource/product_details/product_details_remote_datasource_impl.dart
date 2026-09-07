import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/features/discover/domain/datasource/product_details/product_details_remote_datasource.dart';
import 'package:housizy/features/discover/domain/models/cart/cart_change_response_model.dart';
import 'package:housizy/features/discover/domain/models/cart/update_cart_request_model.dart';
import 'package:housizy/features/discover/domain/models/product_details/product_details_response_model.dart';
import 'package:housizy/features/discover/domain/models/product_details/product_ratings_response_model.dart';

class ProductDetailsRemoteDatasourceImpl
    implements ProductDetailsRemoteDatasource {
  final ApiClient apiClient;
  ProductDetailsRemoteDatasourceImpl(this.apiClient);
  @override
  Future<ProductDetailsResponseModel> getProductDetails(
    String productName,
  ) async {
    return await apiClient.get(
      url: ApiConstants.getProductDetails,
      queryParameters: {'listingId': productName},
      parser: ProductDetailsResponseModel.fromJson,
    );
  }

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

  @override
  Future<ProductRatingsResponseModel> getProductReviews({
    required String productId,
    required int page,
  }) {
    return apiClient.get(
      url: ApiConstants.getProductReviews,
      queryParameters: {'productId': productId, 'page': page, 'limit': 15},
      parser: ProductRatingsResponseModel.fromJson,
    );
  }
}
