import 'package:housizy/features/discover/domain/models/product_details/product_details_model.dart';

abstract class ProductDetailsRemoteDatasource {
  Future<ProductDetailsResponseModel> getProductDetails(String productName);
}
