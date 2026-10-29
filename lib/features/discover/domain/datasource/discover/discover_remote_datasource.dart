import 'package:housizy/features/discover/domain/models/discover/discover_response_model.dart';
import 'package:housizy/features/discover/domain/models/discover/filter_response_mdels.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_response_model.dart';

abstract class DiscoverRemoteDatasource {
  Future<DiscoverResponseModel> getDiscoverData({String? name, int page = 1});

  Future<DiscoverProductResponseModel> getProducts({
    String? subCategoryId,
    String? categoryId,
    List<String>? brands,
    int? minPrice,
    int? maxPrice,
    int? rating,
    bool? isExpressDelivery,
    int page = 1,
  });

Future<FilterProductResponseModel> filterProducts({
  required String category,
  List<String>? brands,
  int? minPrice,
  int? maxPrice,
  int? rating,
  bool? express,
  String? search,
  String? sortBy,
  int page = 1,
  int limit = 20,
});
}