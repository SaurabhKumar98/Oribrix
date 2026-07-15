import 'package:housizy/features/discover/domain/datasource/product_details/product_details_remote_datasource.dart';
import 'package:housizy/features/discover/domain/models/product_details/product_details_model.dart';
import 'package:housizy/features/discover/domain/repository/product_details/product_details_repository.dart';

class ProductDetailsRepositoryImpl implements ProductDetailsRepository {
  final ProductDetailsRemoteDatasource datasource;
  ProductDetailsRepositoryImpl(this.datasource);
  @override
  Future<ProductDetailsResponseModel> getProductDetails(String productName) {
    return datasource.getProductDetails(productName);
  }
}
