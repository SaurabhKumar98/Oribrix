import 'package:housizy/features/discover/domain/datasource/discover/discover_remote_datasource.dart';
import 'package:housizy/features/discover/domain/models/discover/discover_response_model.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_response_model.dart';
import 'package:housizy/features/discover/domain/repository/discover/discover_repository.dart';

class DiscoverRepositoryImpl implements DiscoverRepository {
  final DiscoverRemoteDatasource remoteDatasource;

  DiscoverRepositoryImpl(this.remoteDatasource);

  @override
  Future<DiscoverResponseModel> getDiscoverData({String? name, int page = 1}) {
    return remoteDatasource.getDiscoverData(name: name, page: page);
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
