import 'package:housizy/features/discover/domain/models/cart/cart_change_response_model.dart';
import 'package:housizy/features/discover/domain/models/cart/update_cart_request_model.dart';
import 'package:housizy/features/discover/domain/models/product_details/brand_wise_products_response_model.dart';
import 'package:housizy/features/discover/domain/models/product_details/product_details_response_model.dart';
import 'package:housizy/features/discover/domain/models/product_details/product_ratings_response_model.dart';

abstract class ProductDetailsRemoteDatasource {
  Future<ProductDetailsResponseModel> getProductDetails(String productName);

  Future<CartResponseModel> updateCart({
    required UpdateCartRequestModel request,
  });

  Future<ProductRatingsResponseModel> getProductReviews({
    required String productId,
    required int page,
  });

  Future<BrandWiseProductsResponseModel> getproductsByBrand({
    required String brandId,
    required int page,
    String? search,
  });
}
