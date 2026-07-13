import 'package:housizy/features/discover/domain/datasource/discover_products/discover_products_remote_datasource.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_model.dart';
import 'package:housizy/features/discover/domain/repository/discover_products/discover_products_repository.dart';

class DiscoverProductsRepositoryImpl implements DiscoverProductsRepository {
  final DiscoverProductsRemoteDatasource datasource;

  DiscoverProductsRepositoryImpl(this.datasource);

  @override
  Future<List<DiscoverProductModel>> getProducts(String category) {
    return datasource.getProducts(category);
  }
}
