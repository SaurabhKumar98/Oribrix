import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/features/discover/domain/datasource/product_details/product_details_remote_datasource.dart';
import 'package:housizy/features/discover/domain/models/product_details/product_details_model.dart';

class ProductDetailsRemoteDatasourceImpl
    implements ProductDetailsRemoteDatasource {
  final ApiClient apiClient;
  ProductDetailsRemoteDatasourceImpl(this.apiClient);
  @override
  Future<ProductDetailsResponseModel> getProductDetails(String productName) async {
    return await apiClient.get(
      url: ApiConstants.getProductDetails,
      queryParameters: {'listingId': productName},
      parser: ProductDetailsResponseModel.fromJson,
    );
  }
}
