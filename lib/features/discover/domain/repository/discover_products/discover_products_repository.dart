import 'package:housizy/features/discover/domain/models/discover_products/discover_product_model.dart';

abstract class DiscoverProductsRepository {
  Future<List<DiscoverProductModel>> getProducts(String category);
}
