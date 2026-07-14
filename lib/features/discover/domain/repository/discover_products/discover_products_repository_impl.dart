import 'package:housizy/features/discover/domain/datasource/discover_products/discover_products_remote_datasource.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_model.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_subcategory_model.dart';
import 'package:housizy/features/discover/domain/repository/discover_products/discover_products_repository.dart';

class DiscoverProductsRepositoryImpl implements DiscoverProductsRepository {
  final DiscoverProductsRemoteDatasource remoteDatasource;

  DiscoverProductsRepositoryImpl(this.remoteDatasource);

  @override
  Future<DiscoverSubCategoryResponseModel> getSubCategories({
    required String categoryId,
    int page = 1,
    int limit = 10,
  }) {
    return remoteDatasource.getSubCategories(
      categoryId: categoryId,
      page: page,
      limit: limit,
    );
  }

  @override
  Future<DiscoverProductResponseModel> getProducts({
    String? subCategoryId,
    String? categoryId,
    int page = 1,
    int limit = 10,
  }) {
    return remoteDatasource.getProducts(
      subCategoryId: subCategoryId,
      categoryId: categoryId,
      page: page,
      limit: limit,
    );
  }
}
