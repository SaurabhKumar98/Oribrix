import 'package:housizy/features/discover/domain/datasource/discover/discover_remote_datasource.dart';
import 'package:housizy/features/discover/domain/models/discover/discover_response_model.dart';
import 'package:housizy/features/discover/domain/models/discover/filter_response_mdels.dart';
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

  @override
  Future<FilterOptionsModel> getFilterOptions() {
  return remoteDatasource.getFilterOptions();
}

@override
Future<FilterProductResponseModel> filterProducts({
  required String category,
  String? categoryId,
  List<String>? brands,
  List<String>? brandIds,
  int? minPrice,
  int? maxPrice,
  int? rating,
  bool? express,
  double? latitude,
  double? longitude,
  String? search,
  String? sortBy,
  int page = 1,
  int limit = 20,
}) {
  return remoteDatasource.filterProducts(
    category: category,
    categoryId: categoryId,
    brands: brands,
    brandIds: brandIds,
    minPrice: minPrice,
    maxPrice: maxPrice,
    rating: rating,
    express: express,
    latitude: latitude,
    longitude: longitude,
    search: search,
    sortBy: sortBy,
    page: page,
    limit: limit,
  );
}
}