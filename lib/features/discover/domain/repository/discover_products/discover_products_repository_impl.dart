import 'package:housizy/features/discover/domain/datasource/discover_products/discover_products_remote_datasource.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_response_model.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_subcategory_model.dart';
import 'package:housizy/features/discover/domain/repository/discover_products/discover_products_repository.dart';

class DiscoverProductsRepositoryImpl implements DiscoverProductsRepository {
  final DiscoverProductsRemoteDatasource remoteDatasource;

  DiscoverProductsRepositoryImpl(this.remoteDatasource);

  @override
  Future<DiscoverSubCategoryResponseModel> getSubCategories({
    required String categoryId,
    int page = 1,
  }) {
    return remoteDatasource.getSubCategories(
      categoryId: categoryId,
      page: page,
    );
  }

  @override
  Future<DiscoverProductResponseModel> getProducts({
    String? subCategoryId,
    String? categoryId,
    List<String>? brands,
    int? minPrice,
    int? maxPrice,
    int? rating,
    bool? isExpressDelivery,
    int page = 1,
  }) {
    return remoteDatasource.getProducts(
      subCategoryId: subCategoryId,
      categoryId: categoryId,
      brands: brands,
      minPrice: minPrice,
      maxPrice: maxPrice,
      rating: rating,
      isExpressDelivery: isExpressDelivery,
      page: page,
    );
  }
}
