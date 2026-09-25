import 'package:housizy/features/discover/domain/datasource/product_details/product_details_remote_datasource.dart';
import 'package:housizy/features/discover/domain/models/cart/cart_change_response_model.dart';
import 'package:housizy/features/discover/domain/models/cart/update_cart_request_model.dart';
import 'package:housizy/features/discover/domain/models/product_details/brand_wise_products_response_model.dart';
import 'package:housizy/features/discover/domain/models/product_details/product_details_response_model.dart';
import 'package:housizy/features/discover/domain/models/product_details/product_ratings_response_model.dart';
import 'package:housizy/features/discover/domain/repository/product_details/product_details_repository.dart';

class ProductDetailsRepositoryImpl implements ProductDetailsRepository {
  final ProductDetailsRemoteDatasource datasource;
  ProductDetailsRepositoryImpl(this.datasource);
  @override
  Future<ProductDetailsResponseModel> getProductDetails(String productName) {
    return datasource.getProductDetails(productName);
  }

  @override
  Future<CartResponseModel> updateCart({
    required UpdateCartRequestModel request,
  }) {
    return datasource.updateCart(request: request);
  }

  @override
  Future<ProductRatingsResponseModel> getProductReviews({
    required String productId,
    required int page,
  }) {
    return datasource.getProductReviews(productId: productId, page: page);
  }

  @override
  Future<BrandWiseProductsResponseModel> getProductsByBrand({
    required String brandId,
    required int page,
    String? search,
  }) {
    return datasource.getproductsByBrand(
      brandId: brandId,
      page: page,
      search: search,
    );
  }
}
