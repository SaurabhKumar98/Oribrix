import 'package:housizy/features/discover/domain/models/product_details/product_details_model.dart';

abstract class ProductDetailsRepository {
  Future<ProductDetailsModel> getProductDetails(String productName);
}
